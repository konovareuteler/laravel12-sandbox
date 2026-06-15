<?php

declare(strict_types=1);

namespace App\Http\Controllers\Testing;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Throwable;

/**
 * Class HelloWorldController.
 */
class HelloWorldController extends Controller
{
    /**
     * Health-Check Endpoint.
     *
     * @return JsonResponse
     */
    public function index(): JsonResponse
    {
        $database = ['connection' => false];

        try {
            DB::connection()->getPdo();
            $database['connection'] = true;
        } catch (Throwable $e) {
            $database['error'] = $e->getMessage();
        }

        return response()->json([
            'message'  => 'Hello, world!',
            'now'      => now()->toIso8601String(),
            'database' => $database,
        ], $database['connection'] ? 200 : 503);
    }
}
