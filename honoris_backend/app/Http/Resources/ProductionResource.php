<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProductionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'prodid' => $this->prodid,
            'datewip' => $this->datewip,
            'itemid' => $this->itemid,
            'itemname' => $this->itemname,
            'unitid' => $this->unitid,
            'qty' => $this->qty,
            'remark' => $this->remark,
            'item' => new ItemResource($this->whenLoaded('item')),
        ];
    }
}
