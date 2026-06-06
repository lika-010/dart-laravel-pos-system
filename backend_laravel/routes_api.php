
<?php

use Illuminate\Support\Facades\Route;

Route::post('/login', function () {
    return response()->json(['token' => 'demo-token']);
});

Route::get('/products', function () {
    return response()->json([]);
});
