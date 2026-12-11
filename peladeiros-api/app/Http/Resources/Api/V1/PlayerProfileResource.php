<?php

namespace App\Http\Resources\Api\V1;

use App\Models\PlayerProfile;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin PlayerProfile */
class PlayerProfileResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $baseUrl = rtrim($request->getSchemeAndHttpHost() ?: config('app.url'), '/');

        return [
            'user_id' => $this->user_id,
            'full_name' => $this->full_name,
            'photo_url' => $this->photo_path
                ? $baseUrl.'/storage/'.ltrim($this->photo_path, '/')
                : null,
            'province' => $this->whenLoaded('province', fn () => [
                'id' => $this->province->id,
                'name' => $this->province->name,
                'code' => $this->province->code,
            ]),
            'municipality' => $this->whenLoaded('municipality', fn () => [
                'id' => $this->municipality->id,
                'name' => $this->municipality->name,
            ]),
            'position' => $this->position,
            'bio' => $this->bio,
            'statistics' => [
                'matches' => $this->matches_count,
                'goals' => $this->goals_count,
                'teams' => $this->active_teams_count,
            ],
        ];
    }
}
