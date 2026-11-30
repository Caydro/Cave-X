<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Auth\LoginRequest;
use App\Http\Requests\Api\V1\Auth\RegisterRequest;
use App\Http\Requests\Api\V1\Auth\ResetPasswordRequest;
use App\Http\Requests\Api\V1\Auth\SendOtpRequest;
use App\Http\Requests\Api\V1\Auth\VerifyOtpRequest;
use App\Models\User;
use App\Services\Auth\OtpService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function __construct(
        protected OtpService $otpService
    ) {}

    /**
     * Customer Registration.
     */
    public function register(RegisterRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $user = User::create([
            'name' => $validated['name'],
            'email' => strtolower($validated['email']),
            'phone' => $validated['phone'],
            'password' => Hash::make($validated['password']),
            'status' => 'active',
        ]);

        // Assign default customer role
        $user->assignRole('customer');

        // Generate auth token
        $token = $user->createToken('mobile_app')->plainTextToken;

        // Generate phone verification OTP
        $otp = $this->otpService->generate($user->phone, 'verification');

        return ApiResponse::success(
            data: [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'status' => $user->status,
                    'is_phone_verified' => false,
                    'roles' => $user->getRoleNames(),
                ],
                'token' => $token,
                'token_type' => 'Bearer',
                'otp_debug' => config('app.debug') ? $otp : null,
            ],
            message: 'Registration successful. Please verify your phone number.',
            code: 201
        );
    }

    /**
     * User Login (Email or Phone + Password).
     */
    public function login(LoginRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $login = $validated['login'];

        $user = User::where('email', strtolower($login))
            ->orWhere('phone', $login)
            ->first();

        if (! $user || ! Hash::check($validated['password'], $user->password)) {
            throw ValidationException::withMessages([
                'login' => ['Invalid credentials provided.'],
            ]);
        }

        if ($user->status === 'suspended') {
            return ApiResponse::error(
                message: 'Your account has been suspended. Please contact support.',
                code: 403
            );
        }

        if ($user->status === 'deleted' || $user->deleted_at !== null) {
            return ApiResponse::error(
                message: 'This account has been deleted.',
                code: 403
            );
        }

        $deviceName = $validated['device_name'] ?? 'mobile_app';
        $token = $user->createToken($deviceName)->plainTextToken;

        return ApiResponse::success(
            data: [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'status' => $user->status,
                    'is_phone_verified' => $user->phone_verified_at !== null,
                    'roles' => $user->getRoleNames(),
                ],
                'token' => $token,
                'token_type' => 'Bearer',
            ],
            message: 'Login successful'
        );
    }

    /**
     * Send OTP for phone verification or login.
     */
    public function sendOtp(SendOtpRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $purpose = $validated['purpose'] ?? 'verification';

        $otp = $this->otpService->generate($validated['identifier'], $purpose);

        return ApiResponse::success(
            data: [
                'identifier' => $validated['identifier'],
                'purpose' => $purpose,
                'expires_in_seconds' => 300,
                'otp_debug' => config('app.debug') ? $otp : null,
            ],
            message: 'Verification code sent successfully'
        );
    }

    /**
     * Verify OTP code.
     */
    public function verifyOtp(VerifyOtpRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $purpose = $validated['purpose'] ?? 'verification';

        $isValid = $this->otpService->verify($validated['identifier'], $validated['code'], $purpose);

        if (! $isValid) {
            return ApiResponse::error(
                message: 'The verification code is invalid or has expired.',
                code: 422
            );
        }

        // If purpose is phone verification, mark user as verified
        $user = User::where('phone', $validated['identifier'])
            ->orWhere('email', $validated['identifier'])
            ->first();

        if ($user && $purpose === 'verification') {
            $user->update(['phone_verified_at' => now()]);
        }

        return ApiResponse::success(
            data: [
                'verified' => true,
                'identifier' => $validated['identifier'],
            ],
            message: 'Code verified successfully'
        );
    }

    /**
     * Forgot Password (issues reset OTP).
     */
    public function forgotPassword(SendOtpRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $identifier = $validated['identifier'];

        $user = User::where('email', strtolower($identifier))
            ->orWhere('phone', $identifier)
            ->first();

        if (! $user) {
            // Return success anyway to avoid user enumeration
            return ApiResponse::success(
                message: 'If the account exists, a password reset code has been sent.'
            );
        }

        $otp = $this->otpService->generate($identifier, 'password_reset');

        return ApiResponse::success(
            data: [
                'identifier' => $identifier,
                'otp_debug' => config('app.debug') ? $otp : null,
            ],
            message: 'Password reset code sent successfully'
        );
    }

    /**
     * Reset Password using verified OTP code.
     */
    public function resetPassword(ResetPasswordRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $identifier = $validated['identifier'];

        $isValid = $this->otpService->verify($identifier, $validated['code'], 'password_reset');

        if (! $isValid) {
            return ApiResponse::error(
                message: 'Invalid or expired password reset code.',
                code: 422
            );
        }

        $user = User::where('email', strtolower($identifier))
            ->orWhere('phone', $identifier)
            ->first();

        if (! $user) {
            return ApiResponse::error(
                message: 'User account not found.',
                code: 404
            );
        }

        $user->update([
            'password' => Hash::make($validated['password']),
        ]);

        // Revoke all existing tokens across all devices
        $user->tokens()->delete();

        return ApiResponse::success(
            message: 'Password has been reset successfully. Please login with your new password.'
        );
    }

    /**
     * Current Authenticated User Profile.
     */
    public function me(Request $request): JsonResponse
    {
        $user = $request->user();

        return ApiResponse::success(
            data: [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone,
                'status' => $user->status,
                'is_phone_verified' => $user->phone_verified_at !== null,
                'roles' => $user->getRoleNames(),
                'created_at' => $user->created_at?->toISOString(),
            ],
            message: 'User profile retrieved'
        );
    }

    /**
     * Update Authenticated User Profile (Name, Email, Phone).
     */
    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'name' => ['required', 'string', 'max:150'],
            'email' => ['required', 'string', 'email', 'max:150', 'unique:users,email,'.$user->id],
            'phone' => ['nullable', 'string', 'max:25', 'unique:users,phone,'.$user->id],
        ]);

        $user->update([
            'name' => $validated['name'],
            'email' => strtolower($validated['email']),
            'phone' => $validated['phone'] ?? $user->phone,
        ]);

        return ApiResponse::success(
            data: [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'status' => $user->status,
                    'is_phone_verified' => $user->phone_verified_at !== null,
                    'roles' => $user->getRoleNames(),
                    'created_at' => $user->created_at?->toISOString(),
                ],
            ],
            message: 'Profile updated successfully.'
        );
    }

    /**
     * Change Password for Authenticated User.
     */
    public function updatePassword(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'current_password' => ['required', 'string'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        if (! Hash::check($validated['current_password'], $user->password)) {
            throw ValidationException::withMessages([
                'current_password' => ['The provided current password does not match your account password.'],
            ]);
        }

        $user->update([
            'password' => Hash::make($validated['password']),
        ]);

        return ApiResponse::success(
            message: 'Password updated successfully.'
        );
    }

    /**
     * User Logout (Revoke current token).
     */
    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return ApiResponse::success(
            message: 'Logged out successfully'
        );
    }

    /**
     * Logout from all devices.
     */
    public function logoutAll(Request $request): JsonResponse
    {
        $request->user()->tokens()->delete();

        return ApiResponse::success(
            message: 'Logged out from all devices successfully'
        );
    }

    /**
     * In-App Account Deletion (App Store / Google Play Mandatory Compliance).
     */
    public function deleteAccount(Request $request): JsonResponse
    {
        $user = $request->user();

        // Anonymize personal identifiable information
        $user->tokens()->delete();
        $user->update([
            'name' => 'Deleted User #'.$user->id,
            'email' => "deleted_{$user->id}_".time().'@cavex.local',
            'phone' => null,
            'status' => 'deleted',
            'deleted_at' => now(),
        ]);

        return ApiResponse::success(
            message: 'Your account and personal data have been permanently deleted.'
        );
    }
}
