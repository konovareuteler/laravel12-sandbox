<?php

declare(strict_types=1);

use App\Http\Controllers\Testing\HelloWorldController;
use Illuminate\Support\Facades\Route;

Route::get('/hello-world', [HelloWorldController::class, 'index']);
