<?php

use App\Http\Controllers\HasilUjiController;
use Illuminate\Support\Facades\Route;

Route::get('/hasil-uji', [HasilUjiController::class, 'create'])->name('hasil-uji.create');
Route::post('/hasil-uji', [HasilUjiController::class, 'store'])->name('hasil-uji.store');

Route::get('/', function () {
    return view('welcome');
});
