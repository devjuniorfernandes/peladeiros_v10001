<?php

namespace App\Http\Requests\Api\V1\Match;

use App\Models\Team;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreMatchRequest extends FormRequest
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
            'inviting_team_id' => ['required', 'integer', 'exists:teams,id'],
            'invited_team_id' => ['required', 'integer', 'exists:teams,id', 'different:inviting_team_id'],
            'match_date' => ['required', 'date', 'after_or_equal:today'],
            'match_time' => ['required', 'date_format:H:i'],
            'field_id' => ['nullable', 'integer', 'exists:fields,id', 'required_without:field_name'],
            'field_name' => ['nullable', 'string', 'min:2', 'max:150', 'required_without:field_id'],
            'alternative_days' => ['nullable', 'array'],
            'alternative_days.*' => ['string', Rule::in(Team::DAYS)],
            'observations' => ['nullable', 'string', 'max:1000'],
            'is_open_for_players' => ['sometimes', 'boolean'],
            'open_slots_limit' => ['nullable', 'integer', 'min:1', 'max:50'],
        ];
    }
}
