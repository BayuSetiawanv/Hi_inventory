<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'itemid' => $this->itemid,
            'itemname' => $this->itemname,
            'itemdesc' => $this->itemdesc,
            'unitid' => $this->unitid,
            // Add other item fields as needed
        ];
    }
}
            