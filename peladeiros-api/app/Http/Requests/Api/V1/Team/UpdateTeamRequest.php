<?php

namespace App\Http\Requests\Api\V1\Team;

use App\Models\Team;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateTeamRequest extends FormRequest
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
            'name' => ['sometimes', 'string', 'min:2', 'max:120'],
            'province_id' => ['sometimes', 'integer', 'exists:provinces,id'],
            'municipality_id' => ['sometimes', 'integer', 'exists:municipalities,id'],
            'description' => ['sometimes', 'string', 'min:5', 'max:500'],
            'favorite_field_id' => ['nullable', 'integer', 'exists:fields,id'],
            'favorite_field_custom' => ['nullable', 'string', 'max:150'],
            'available_days' => ['nullable', 'array'],
            'available_days.*' => ['string', Rule::in(Team::DAYS)],
            'is_accepting_players' => ['sometimes', 'boolean'],
        ];
    }
}
