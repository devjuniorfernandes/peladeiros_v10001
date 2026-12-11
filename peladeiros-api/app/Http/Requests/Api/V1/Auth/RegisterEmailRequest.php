<?php

namespace App\Http\Requests\Api\V1\Auth;

use Illuminate\Foundation\Http\FormRequest;

class RegisterEmailRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'email' => ['required', 'string', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'string', 'min:8', 'max:128'],
            'device_name' => ['nullable', 'string', 'max:120'],
            'platform' => ['nullable', 'in:android,ios'],
            'fcm_token' => ['nullable', 'string', 'max:512'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'email.required' => 'Introduz o teu endereço de email.',
            'email.email' => 'Introduz um endereço de email válido.',
            'email.unique' => 'Já existe uma conta registada com este email.',
            'password.required' => 'Introduz uma palavra-passe.',
            'password.min' => 'A palavra-passe deve ter pelo menos 8 caracteres.',
        ];
    }
}
