<?php

namespace App\Http\Controllers;

use App\Models\Table;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\URL;
use SimpleSoftwareIO\QrCode\Facades\QrCode;

class TableController extends Controller
{
    public function home(Request $request)
    {
        // کۆدی مێزەکان تەنها بۆ خودی ئەو کۆمپیوتەرە دەردەکەون کە سێرڤەرەکەی لەسەرە، نەک بۆ کڕیار
        $isServer = app()->isLocal()
            && in_array($request->ip(), ['127.0.0.1', '::1', parse_url(config('app.url'), PHP_URL_HOST)], true);

        $tables = $isServer
            ? Table::orderBy('id')->get()->map(fn (Table $t) => [
                'number' => $t->table_number,
                'menu' => $t->menuUrl(),
                'print' => $this->printPath($t),
                'qr' => QrCode::size(200)->margin(1)->errorCorrection('M')->generate($t->menuUrl()),
            ])
            : collect();

        return view('home', compact('tables', 'isServer'));
    }

    // لینکی چاپکردن واژۆکراوە، تەنها بەڕێوەبەر دەستی دەکەوێت
    private function printPath(Table $table): string
    {
        return URL::temporarySignedRoute('tables.print', now()->addDay(), $table, absolute: false);
    }

    public function index()
    {
        $tables = Table::orderBy('id')->get()->map(fn (Table $t) => [
            'id' => $t->id,
            'table_number' => $t->table_number,
            'print_path' => $this->printPath($t),
        ]);

        return response()->json(['status' => 'success', 'data' => $tables]);
    }

    public function store(Request $request)
    {
        $data = $request->validate(['table_number' => 'required|string|max:20|unique:tables,table_number']);

        return response()->json(['status' => 'success', 'data' => Table::create($data)->only('id', 'table_number')], 201);
    }

    public function print(Table $table)
    {
        $qrCode = QrCode::size(300)->margin(1)->errorCorrection('M')->generate($table->menuUrl());

        return view('print-qr', compact('table', 'qrCode'));
    }
}
