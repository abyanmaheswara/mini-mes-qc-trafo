<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class HasilUjiController extends Controller
{
    public function create()
    {
        return view('hasil-uji', ['units' => DB::table('trafo')->orderBy('nomor_seri')->get(['id', 'nomor_seri'])]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'trafo_id' => ['required', 'integer', 'exists:trafo,id'],
            'nilai_ukur' => ['required', 'numeric', 'min:0'],
        ]);

        DB::table('hasil_uji')->insert($data + [
            'jenis_uji' => 'Tegangan keluaran (simulasi)',
            'satuan' => 'V',
            'batas_min' => 215,
            'batas_max' => 225,
        ]);

        return redirect()->route('hasil-uji.create')->with('pesan', 'Hasil uji tersimpan.');
    }
}
