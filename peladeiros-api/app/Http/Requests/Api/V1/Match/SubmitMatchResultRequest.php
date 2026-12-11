<?php

namespace App\Http\Requests\Api\V1\Match;

use Illuminate\Foundation\Http\FormRequest;

class SubmitMatchResultRequest extends FormRequest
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
            'inviting_team_score' => ['required', 'integer', 'min:0', 'max:99'],
            'invited_team_score' => ['required', 'integer', 'min:0', 'max:99'],
            'goals' => ['nullable', 'array'],
            'goals.*.team_id' => ['required_with:goals', 'integer', 'exists:teams,id'],
            'goals.*.player_user_id' => ['required_with:goals', 'integer', 'exists:users,id'],
            'goals.*.goals_count' => ['required_with:goals', 'integer', 'min:1', 'max:50'],
        ];
    }
}
