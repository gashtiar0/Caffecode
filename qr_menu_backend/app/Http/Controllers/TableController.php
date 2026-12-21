<?php

namespace App\Http\Controllers;

use App\Models\Table;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\URL;
use SimpleSoftwareIO\QrCode\Facades\QrCode;

class TableController extends Controller
{
    public function index()
    {
        $tables = Table::orderBy('id')->get()->map(fn (Table $t) => [
            'id' => $t->id,
            'table_number' => $t->table_number,
            // لینکی چاپکردن واژۆکراوە، تەنها بەڕێوەبەر دەستی دەکەوێت
            'print_path' => URL::temporarySignedRoute('tables.print', now()->addDay(), $t, absolute: false),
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
