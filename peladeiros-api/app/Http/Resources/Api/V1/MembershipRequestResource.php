<?php

namespace App\Http\Resources\Api\V1;

use App\Models\TeamMembershipRequest;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin TeamMembershipRequest */
class MembershipRequestResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'direction' => $this->direction,
            'status' => $this->status,
            'message' => $this->message,
            'created_at' => $this->created_at?->toIso8601String(),
            'responded_at' => $this->responded_at?->toIso8601String(),
            'team' => $this->whenLoaded('team', fn () => new TeamResource($this->team)),
            'player' => $this->whenLoaded('player', function () {
                $profile = $this->player->playerProfile;

                return $profile ? new PlayerProfileResource($profile) : [
                    'user_id' => $this->player->id,
                    'full_name' => $this->player->phone_e164,
                ];
            }),
        ];
    }
}
