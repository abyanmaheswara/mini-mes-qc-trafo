<!doctype html>
<html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Input hasil uji trafo</title></head>
<body><main>
<h1>Input hasil uji trafo</h1>
<p>Tegangan keluaran (simulasi). Rentang lulus: 215–225 V.</p>
@if(session('pesan')) <p role="status">{{ session('pesan') }}</p> @endif
@if($errors->any()) <ul role="alert">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul> @endif
<form method="post" action="{{ route('hasil-uji.store') }}">
    @csrf
    <p><label>Nomor seri <select name="trafo_id" required><option value="">Pilih unit</option>
    @foreach($units as $unit)<option value="{{ $unit->id }}" @selected(old('trafo_id') == $unit->id)>{{ $unit->nomor_seri }}</option>@endforeach
    </select></label></p>
    <p><label>Tegangan terukur (V) <input type="number" name="nilai_ukur" min="0" step="any" value="{{ old('nilai_ukur') }}" required></label></p>
    <button type="submit">Simpan</button>
</form></main></body></html>
