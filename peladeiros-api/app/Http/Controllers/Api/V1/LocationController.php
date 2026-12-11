<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Field;
use App\Models\Municipality;
use App\Models\Province;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class LocationController extends Controller
{
    public function provinces(): JsonResponse
    {
        $provinces = Province::query()
            ->where('is_active', true)
            ->orderBy('name')
            ->get(['id', 'name', 'code']);

        return response()->json(['data' => $provinces]);
    }

    public function municipalities(Province $province): JsonResponse
    {
        $municipalities = Municipality::query()
            ->where('province_id', $province->id)
            ->where('is_active', true)
            ->orderBy('name')
            ->get(['id', 'province_id', 'name']);

        return response()->json(['data' => $municipalities]);
    }

    public function allMunicipalities(): JsonResponse
    {
        $municipalities = Municipality::query()
            ->where('is_active', true)
            ->with('province:id,name')
            ->orderBy('name')
            ->get(['id', 'province_id', 'name'])
            ->map(fn (Municipality $m) => [
                'id' => $m->id,
                'province_id' => $m->province_id,
                'name' => $m->province ? "{$m->name} ({$m->province->name})" : $m->name,
            ]);

        return response()->json(['data' => $municipalities]);
    }

    public function fields(Request $request): JsonResponse
    {
        $query = Field::query()->with(['province:id,name', 'municipality:id,name', 'team:id,name']);

        if ($request->filled('province_id')) {
            $query->where('province_id', $request->integer('province_id'));
        }
        if ($request->filled('municipality_id')) {
            $query->where('municipality_id', $request->integer('municipality_id'));
        }
        if ($request->filled('team_id')) {
            $query->where('team_id', $request->integer('team_id'));
        }
        if ($request->filled('official')) {
            $query->where('is_verified', $request->boolean('official'));
        }
        if ($request->filled('q')) {
            $term = trim((string) $request->string('q'));
            $query->where('name', 'like', "%{$term}%");
        }

        $fields = $query->orderByDesc('is_verified')->orderBy('name')->limit(80)->get();

        return response()->json([
            'data' => $fields->map(fn (Field $f) => $this->formatField($f)),
        ]);
    }

    public function storeField(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:150'],
            'province_id' => ['required', 'integer', 'exists:provinces,id'],
            'municipality_id' => ['required', 'integer', 'exists:municipalities,id'],
            'address' => ['nullable', 'string', 'max:255'],
            'team_id' => ['nullable', 'integer', 'exists:teams,id'],
        ]);

        if (! empty($validated['team_id']) && ! $request->user()->isManagerOf((int) $validated['team_id'])) {
            return response()->json([
                'message' => 'Apenas administradores da equipa podem registar campos para esta equipa.',
                'error_code' => 'FORBIDDEN',
            ], 403);
        }

        $field = Field::query()->create([
            ...$validated,
            'created_by_user_id' => $request->user()->id,
            'is_verified' => false,
        ]);

        $field->load(['province:id,name', 'municipality:id,name', 'team:id,name']);

        return response()->json([
            'data' => $this->formatField($field),
            'message' => 'Campo registado com sucesso.',
        ], 201);
    }

    /**
     * @return array<string, mixed>
     */
    private function formatField(Field $field): array
    {
        return [
            'id' => $field->id,
            'name' => $field->name,
            'address' => $field->address,
            'province_id' => $field->province_id,
            'municipality_id' => $field->municipality_id,
            'province' => $field->province ? ['id' => $field->province->id, 'name' => $field->province->name] : null,
            'municipality' => $field->municipality ? ['id' => $field->municipality->id, 'name' => $field->municipality->name] : null,
            'team_id' => $field->team_id,
            'team_name' => $field->team?->name,
            'is_verified' => (bool) $field->is_verified,
            'is_official' => (bool) $field->is_verified,
        ];
    }
}
