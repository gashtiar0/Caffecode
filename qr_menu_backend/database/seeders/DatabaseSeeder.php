<?php

namespace Database\Seeders;

use App\Models\Table;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // هەژماری بەڕێوەبەر بەم فەرمانە دروست بکە: php artisan admin:create you@example.com
        foreach (['1', '2', '3', '4', '5'] as $number) {
            Table::firstOrCreate(['table_number' => $number]);
        }
    }
}
