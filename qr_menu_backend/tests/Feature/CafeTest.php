<?php

namespace Tests\Feature;

use App\Models\Order;
use App\Models\Product;
use App\Models\SaleLog;
use App\Models\Table;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CafeTest extends TestCase
{
    use RefreshDatabase;

    private function order(Table $table, array $items, array $extra = [])
    {
        return $this->post("/menu/{$table->token}/order", ['cart_data' => json_encode($items)] + $extra);
    }

    public function test_order_uses_database_prices_and_the_scanned_table(): void
    {
        [$one, $two] = [Table::create(['table_number' => '1']), Table::create(['table_number' => '2'])];
        $coffee = Product::create(['name' => 'Coffee', 'price' => 2500]);

        $this->order($two, [['id' => $coffee->id, 'qty' => 2, 'price' => 1]], [
            'total_price' => 1, 'table_number' => '1', 'note' => 'بێ شەکر',
        ])->assertRedirect("/menu/{$two->token}")->assertSessionHas('success');

        $order = Order::sole();
        $this->assertEquals(5000, $order->total_price);
        $this->assertSame($two->id, $order->table_id);
        $this->assertSame('بێ شەکر', $order->note);
        $this->get("/menu/{$two->token}")->assertOk()->assertSee('Coffee');
        $this->get('/menu/1')->assertNotFound();
    }

    public function test_bad_or_unavailable_items_are_rejected(): void
    {
        $table = Table::create(['table_number' => '1']);
        $off = Product::create(['name' => 'Tea', 'price' => 1000, 'is_available' => false]);

        foreach ([[], [['id' => $off->id, 'qty' => 1]], [['id' => $off->id, 'qty' => -5]], [['id' => 999, 'qty' => 1]]] as $items) {
            $this->order($table, $items)->assertSessionHas('error');
        }
        $this->assertDatabaseCount('orders', 0);
    }

    public function test_admin_api_needs_login(): void
    {
        $this->get('/api/admin/orders')->assertUnauthorized();
        $this->delete('/api/admin/products/1')->assertUnauthorized();

        User::create(['name' => 'Admin', 'email' => 'a@example.com', 'password' => 'secret-pass']);
        $this->postJson('/api/admin/login', ['email' => 'a@example.com', 'password' => 'wrong'])->assertStatus(422);
        $token = $this->postJson('/api/admin/login', ['email' => 'a@example.com', 'password' => 'secret-pass'])
            ->assertOk()->json('token');
        $this->withToken($token)->getJson('/api/admin/orders')->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_sales_are_recorded_once_on_complete_and_survive_changes(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $table = Table::create(['table_number' => '1']);
        $coffee = Product::create(['name' => 'Coffee', 'price' => 2500]);
        $this->order($table, [['id' => $coffee->id, 'qty' => 2]]);
        $this->order($table, [['id' => $coffee->id, 'qty' => 3]]);
        [$first, $second] = Order::orderBy('id')->get();

        $this->postJson("/api/admin/orders/{$first->id}/complete")->assertOk();
        $this->postJson("/api/admin/orders/{$first->id}/complete")->assertOk();
        $this->deleteJson("/api/admin/orders/{$second->id}")->assertOk();
        $this->putJson("/api/admin/products/{$coffee->id}/price", ['price' => 9000])->assertOk();
        $this->deleteJson("/api/admin/products/{$coffee->id}")->assertOk();

        $this->assertSame(1, SaleLog::count());
        $this->getJson('/api/admin/analytics')->assertOk()
            ->assertJson(['total_revenue' => 5000, 'total_items' => 2])
            ->assertJsonPath('recent_logs.0.product.name', 'Coffee');
        $this->getJson('/api/admin/orders?status=completed')->assertJsonPath('data.0.items.0.product.name', 'Coffee');
        $this->getJson('/api/admin/orders')->assertJsonCount(0, 'data');
    }

    public function test_only_real_images_can_be_uploaded(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->postJson('/api/admin/products/add', [
            'name' => 'X', 'price' => 1000, 'image' => UploadedFile::fake()->createWithContent('shell.php', '<?php echo 1;'),
        ])->assertStatus(422);

        $image = $this->postJson('/api/admin/products/add', [
            'name' => 'X', 'price' => 1000, 'image' => UploadedFile::fake()->createWithContent('a.png', base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==')),
        ])->assertCreated()->json('data.image');
        $this->assertFileExists(public_path("uploads/$image"));
        unlink(public_path("uploads/$image"));
    }

    public function test_qr_page_needs_the_signed_link(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->postJson('/api/admin/tables', ['table_number' => '7'])->assertCreated();
        $this->postJson('/api/admin/tables', ['table_number' => '7'])->assertStatus(422);
        $this->get('/print-qr/1')->assertForbidden();
        $this->get($this->getJson('/api/admin/tables')->json('data.0.print_path'))->assertOk()->assertSee('<svg', false);
    }

    public function test_home_shows_table_codes_only_on_the_server_computer(): void
    {
        config(['app.url' => 'http://192.168.1.158:8000']);
        $this->app['env'] = 'local';
        $table = Table::create(['table_number' => '1']);

        foreach (['127.0.0.1' => true, '192.168.1.158' => true, '192.168.1.20' => false] as $ip => $visible) {
            $page = $this->withServerVariables(['REMOTE_ADDR' => $ip])->get('/')->assertOk();
            $visible ? $page->assertSee($table->token) : $page->assertDontSee($table->token);
        }

        $this->app['env'] = 'production';
        $this->withServerVariables(['REMOTE_ADDR' => '127.0.0.1'])->get('/')->assertDontSee($table->token);
    }

    public function test_product_can_be_edited_and_sales_are_grouped_by_day(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $table = Table::create(['table_number' => '1']);
        $tea = Product::create(['name' => 'Tea', 'price' => 1000]);

        $this->putJson("/api/admin/products/{$tea->id}", ['name' => 'Chai', 'price' => 1500, 'category' => 'hot'])
            ->assertOk()->assertJsonPath('data.category', 'hot');
        $this->putJson("/api/admin/products/{$tea->id}", ['name' => 'Chai', 'price' => 1500, 'category' => 'nope'])
            ->assertStatus(422);

        $this->order($table, [['id' => $tea->id, 'qty' => 2]]);
        $this->postJson('/api/admin/orders/'.Order::sole()->id.'/complete')->assertOk();
        SaleLog::create(['product_id' => $tea->id, 'amount_sold' => 1, 'unit_price' => 700, 'sale_date' => now()->subDays(2)]);
        SaleLog::create(['product_id' => $tea->id, 'amount_sold' => 1, 'unit_price' => 900, 'sale_date' => now()->subDays(9)]);

        $this->getJson('/api/admin/analytics')->assertJsonCount(7, 'daily')
            ->assertJson(['today_revenue' => 3000, 'total_revenue' => 4600])
            ->assertJsonPath('daily.4.revenue', 700);
    }
}
