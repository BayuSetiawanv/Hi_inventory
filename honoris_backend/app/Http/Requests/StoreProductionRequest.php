<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreProductionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'prodid' => 'required|string|max:255',
            'itemid' => 'required|string|max:255',
            'itemname' => 'required|string|max:255',
            'datewip' => 'required|date',
            'qty' => 'required|numeric|min:0',
            'unitid' => 'nullable|string|max:50',
            'remarks' => 'nullable|string',
            'location' => 'nullable|string|max:255',
        ];
    }

    public function messages(): array
    {
        return [
            'prodid.required' => 'Production ID is required',
            'itemid.required' => 'Item ID is required',
            'itemname.required' => 'Item name is required',
            'datewip.required' => 'WIP date is required',
            'datewip.date' => 'WIP date must be a valid date',
            'qty.required' => 'Quantity is required',
            'qty.numeric' => 'Quantity must be a number',
            'qty.min' => 'Quantity must be greater than or equal to 0',
        ];
    }
}
