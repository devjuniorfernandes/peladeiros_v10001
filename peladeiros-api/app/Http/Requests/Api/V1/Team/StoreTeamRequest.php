<?php

namespace App\Http\Requests\Api\V1\Team;

use App\Models\Team;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreTeamRequest extends FormRequest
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
            'name' => ['required', 'string', 'min:2', 'max:120'],
            'province_id' => ['required', 'integer', 'exists:provinces,id'],
            'municipality_id' => [
                'required',
                'integer',
                Rule::exists('municipalities', 'id')->where('province_id', $this->integer('province_id')),
            ],
            'description' => ['required', 'string', 'min:5', 'max:500'],
            'favorite_field_id' => ['nullable', 'integer', 'exists:fields,id'],
            'favorite_field_custom' => ['nullable', 'string', 'max:150'],
            'available_days' => ['nullable', 'array'],
            'available_days.*' => ['string', Rule::in(Team::DAYS)],
            'is_accepting_players' => ['sometimes', 'boolean'],
            'admin_name' => ['nullable', 'string', 'min:2', 'max:120'],
        ];
    }
}
