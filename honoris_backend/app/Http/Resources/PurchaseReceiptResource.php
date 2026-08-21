<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PurchaseReceiptResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'purchid' => $this->purchid,
            'itemid' => $this->itemid,
            'itemname' => $this->itemname,
            'vendor' => $this->vendor,
            'vendname' => $this->vendname,
            'hidate' => $this->hidate,
            'qty' => $this->qty,
            'unitid' => $this->unitid,
            'amount' => $this->amount,
            'currencycode' => $this->currencycode,
            'exchangerate' => $this->exchangerate,
            'remarks' => $this->remarks,
            'location' => $this->location,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
            'item' => new ItemResource($this->whenLoaded('item')),
        ];
    }
}
