<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class StockResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'itemid' => $this->itemid,
            'itemname' => $this->itemname,
            'unitid' => $this->unitid,
            'mas_loc' => $this->mas_loc,
            'location' => $this->location,
            'qty' => $this->qty,
            'periode' => $this->periode,
            'item' => new ItemResource($this->whenLoaded('item')),
            'location_detail' => $this->whenLoaded('location'),
        ];
    }
}
