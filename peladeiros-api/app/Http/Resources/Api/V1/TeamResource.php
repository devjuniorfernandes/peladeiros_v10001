<?php

namespace App\Http\Resources\Api\V1;

use App\Models\Team;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Team */
class TeamResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $favoriteFieldName = $this->relationLoaded('favoriteField') && $this->favoriteField
            ? $this->favoriteField->name
            : $this->favorite_field_custom;

        $ratingsCount = isset($this->received_ratings_count)
            ? (int) $this->received_ratings_count
            : $this->receivedRatings()->count();
        $rawAvg = isset($this->received_ratings_avg_rating)
            ? $this->received_ratings_avg_rating
            : ($ratingsCount > 0 ? $this->receivedRatings()->avg('rating') : null);
        $ratingAverage = $ratingsCount > 0 && $rawAvg !== null
            ? round((float) $rawAvg, 1)
            : null;

        $baseUrl = rtrim($request->getSchemeAndHttpHost() ?: config('app.url'), '/');

        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'emblem_url' => $this->emblem_path
                ? $baseUrl.'/storage/'.ltrim($this->emblem_path, '/')
                : null,
            'cover_url' => $this->cover_path
                ? $baseUrl.'/storage/'.ltrim($this->cover_path, '/')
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
            'description' => $this->description,
            'favorite_field_id' => $this->favorite_field_id,
            'favorite_field' => $favoriteFieldName,
            'available_days' => $this->available_days ?? [],
            'is_accepting_players' => $this->is_accepting_players,
            'is_official' => (bool) $this->is_official,
            'rating_average' => $ratingAverage,
            'ratings_count' => $ratingsCount,
            'statistics' => [
                'matches' => $this->matches_count,
                'players' => $this->active_players_count,
            ],
        ];
    }
}
