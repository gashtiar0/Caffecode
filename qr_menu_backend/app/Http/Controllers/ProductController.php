<?php

namespace App\Http\Controllers;

use App\Models\Product;
use App\Models\Table;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class ProductController extends Controller
{
    // مینیو بۆ کڕیار
    public function showMenu(Table $table)
    {
        app()->setLocale(session('locale', 'ku'));

        $products = Product::where('is_available', true)->get();

        return view('menu', compact('products', 'table'));
    }

    public function getProducts()
    {
        return response()->json(['status' => 'success', 'data' => Product::latest('id')->get()]);
    }

    public function storeProduct(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:255',
            'price' => 'required|numeric|min:0|max:99999999',
            'category' => ['nullable', Rule::in(Product::CATEGORIES)],
            'image' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:5120',
        ]);

        $imageName = 'default.png';
        if ($image = $request->file('image')) {
            // پاشگرەکە لە ناوەڕۆکی فایلەکەوە دیاری دەکرێت، نەک لە ناوەکەیەوە
            $imageName = Str::uuid().'.'.$image->extension();
            $image->move(public_path('uploads'), $imageName);
        }

        $product = Product::create([
            'name' => $data['name'],
            'price' => $data['price'],
            'category' => $data['category'] ?? 'other',
            'image' => $imageName,
        ]);

        return response()->json(['status' => 'success', 'data' => $product], 201);
    }

    public function updateProduct(Request $request, Product $product)
    {
        $product->update($request->validate([
            'name' => 'required|string|max:255',
            'price' => 'required|numeric|min:0|max:99999999',
            'category' => ['required', Rule::in(Product::CATEGORIES)],
        ]));

        return response()->json(['status' => 'success', 'data' => $product]);
    }

    public function updatePrice(Request $request, Product $product)
    {
        $product->update($request->validate(['price' => 'required|numeric|min:0|max:99999999']));

        return response()->json(['status' => 'success', 'data' => $product]);
    }

    public function updateAvailability(Request $request, Product $product)
    {
        $product->update($request->validate(['is_available' => 'required|boolean']));

        return response()->json(['status' => 'success', 'data' => $product]);
    }

    public function deleteProduct(Product $product)
    {
        $product->delete();

        return response()->json(['status' => 'success', 'message' => 'Product deleted']);
    }
}
