<?php

namespace App\Http\Requests\Api\V1\Player;

use App\Models\PlayerProfile;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpsertPlayerProfileRequest extends FormRequest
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
        $isUpdate = $this->isMethod('patch') || $this->isMethod('put');
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'full_name' => [$req, 'string', 'min:2', 'max:120'],
            'province_id' => [$req, 'integer', 'exists:provinces,id'],
            'municipality_id' => [
                $req,
                'integer',
                Rule::exists('municipalities', 'id')->where(function ($query) {
                    if ($this->filled('province_id')) {
                        $query->where('province_id', $this->integer('province_id'));
                    }
                }),
            ],
            'position' => [$req, 'string', Rule::in(PlayerProfile::POSITIONS)],
            'bio' => ['nullable', 'string', 'max:300'],
        ];
    }
}
