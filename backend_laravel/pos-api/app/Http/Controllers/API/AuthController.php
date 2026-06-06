<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function login(Request $request)
{
    $credentials = $request->only(
        'email',
        'password'
    );

    $email = $credentials['email'] ?? null;
    $password = $credentials['password'] ?? null;
    $token = null;

    try {
        $token = Auth::guard('api')->attempt($credentials);
    } catch (\RuntimeException $exception) {
        // continue to fallback for legacy/plain passwords
    }

    if (!$token && $email && $password) {
        $user = User::where('email', $email)->first();
        if ($user) {
            if (Hash::check($password, $user->password)) {
                $token = Auth::guard('api')->login($user);
            } elseif ($user->password === $password) {
                $user->password = $password;
                $user->save();
                $token = Auth::guard('api')->login($user);
            }
        }
    }

    if (!$token) {
        return response()->json([
            'message'=>'Invalid Credentials'
        ],401);
    }

    return response()->json([
        'token'=>$token,
        'user'=>Auth::guard('api')->user()
    ]);
}
}
