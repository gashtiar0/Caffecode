<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Product;
use App\Models\ProductSale;
use App\Models\SaleLog;
use App\Models\Table;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class OrderController extends Controller
{
    // لیستی داواکارییەکان بۆ ئەپی بەڕێوەبەر
    public function getOrders(Request $request)
    {
        $request->validate(['status' => 'nullable|in:pending,completed']);
        $status = $request->query('status', 'pending');

        // چاوەڕوانەکان: کۆنترین لە پێشەوە و هەموویان. تەواوبووەکان: دوایین 100.
        $orders = Order::with(['table', 'items.product'])
            ->where('status', $status)
            ->when($status === 'pending', fn ($q) => $q->oldest('id'), fn ($q) => $q->latest('id')->limit(100))
            ->get();

        return response()->json(['status' => 'success', 'data' => $orders]);
    }

    // وەرگرتنی داواکاری لە کڕیارەوە
    public function storeOrder(Request $request, Table $table)
    {
        $validator = Validator::make([
            'note' => $request->input('note'),
            'items' => json_decode((string) $request->input('cart_data'), true),
        ], [
            'note' => 'nullable|string|max:500',
            'items' => 'required|array|min:1|max:50',
            'items.*.id' => 'required|integer|distinct',
            'items.*.qty' => 'required|integer|min:1|max:50',
        ]);

        if ($validator->fails()) {
            return redirect()->route('menu.show', $table)->with('error', 'order_error');
        }

        $data = $validator->validated();
        $quantities = collect($data['items'])->pluck('qty', 'id');

        // نرخ تەنها لە داتابەیسەوە وەردەگیرێت، هەرگیز لە مۆبایلی کڕیارەوە نا
        $products = Product::where('is_available', true)->findMany($quantities->keys());

        if ($products->count() !== $quantities->count()) {
            return redirect()->route('menu.show', $table)->with('error', 'item_unavailable');
        }

        DB::transaction(function () use ($table, $data, $products, $quantities) {
            $order = Order::create([
                'table_id' => $table->id,
                'total_price' => $products->sum(fn ($p) => $p->price * $quantities[$p->id]),
                'status' => 'pending',
                'note' => $data['note'] ?? null,
            ]);

            $order->items()->createMany($products->map(fn ($p) => [
                'product_id' => $p->id,
                'quantity' => $quantities[$p->id],
                'price' => $p->price,
            ])->all());
        });

        return redirect()->route('menu.show', $table)->with('success', 'success_msg');
    }

    // تەواوکردنی داواکاری: تەنها لێرەدا فرۆشتن تۆمار دەکرێت
    public function completeOrder(int $id)
    {
        DB::transaction(function () use ($id) {
            // lock: دوو جار دەستنان بە دوگمەکە فرۆشتنەکە دوو جار تۆمار ناکات
            $order = Order::with('items')->lockForUpdate()->findOrFail($id);

            if ($order->status === 'completed') {
                return;
            }

            foreach ($order->items as $item) {
                SaleLog::create([
                    'product_id' => $item->product_id,
                    'amount_sold' => $item->quantity,
                    'unit_price' => $item->price,
                    'sale_date' => now(),
                ]);

                ProductSale::firstOrCreate(['product_id' => $item->product_id], ['total_sold' => 0])
                    ->increment('total_sold', $item->quantity);
            }

            $order->update(['status' => 'completed']);
        });

        return response()->json(['status' => 'success', 'message' => 'Order completed']);
    }

    // سڕینەوە: داواکارییەکە لادەبات و وەک فرۆشتن حسابی ناکات
    public function deleteOrder(int $id)
    {
        Order::findOrFail($id)->delete(); // order_items بە cascade دەسڕێنەوە

        return response()->json(['status' => 'success', 'message' => 'Order deleted']);
    }

    public function getAnalytics()
    {
        // داهاتی 7 ڕۆژی ڕابردوو، ڕۆژەکانی بێ فرۆشتنیش بە 0
        $perDay = SaleLog::where('sale_date', '>=', now()->subDays(6)->startOfDay())
            ->get(['sale_date', 'amount_sold', 'unit_price'])
            ->groupBy(fn ($log) => $log->sale_date->toDateString())
            ->map(fn ($logs) => (float) $logs->sum(fn ($log) => $log->amount_sold * $log->unit_price));
        $daily = collect(range(6, 0))->map(function ($ago) use ($perDay) {
            $date = now()->subDays($ago)->toDateString();

            return ['date' => $date, 'revenue' => $perDay[$date] ?? 0];
        });

        return response()->json([
            'status' => 'success',
            'daily' => $daily,
            'today_revenue' => $daily->last()['revenue'],
            'top_products' => ProductSale::with('product')->orderByDesc('total_sold')->take(10)->get(),
            'recent_logs' => SaleLog::with('product')
                ->whereBetween('sale_date', [now()->startOfDay(), now()->endOfDay()])
                ->latest('id')
                ->get(),
            'total_revenue' => (float) SaleLog::sum(DB::raw('amount_sold * unit_price')),
            'total_items' => (int) ProductSale::sum('total_sold'),
        ]);
    }
}
