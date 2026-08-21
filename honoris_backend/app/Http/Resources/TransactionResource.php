<?php

namespace App\Http\Resources;


use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Http\Resources\ItemResource;

class TransactionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'itemid' => $this->itemid,
            'itemname' => $this->itemname,
            'transtype' => $this->transtype,
            'transtype_text' => $this->transtype == 2 ? 'Receipt' : 'Issue',
            'stat_rec' => $this->stat_rec,
            'stat_iss' => $this->stat_iss,
            'transdate' => $this->transdate,
            'ref' => $this->ref,
            'mas_loc' => $this->mas_loc,
            'location' => $this->location,
            'to_masloc' => $this->to_masloc,
            'to_location' => $this->to_location,
            'unitid' => $this->unitid,
            'qty' => $this->qty,
            'bc_date' => $this->bc_date,
            'bcnum' => $this->bcnum,
            'dok_bc' => $this->dok_bc,
            'item' => new ItemResource($this->whenLoaded('item')),
            'location_detail' => $this->whenLoaded('location'),
        ];
    }
}

