<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StorePurchaseReceiptRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'purchid' => 'required|string|max:255',
            'itemid' => 'required|string|max:255',
            'itemname' => 'required|string|max:255',
            'vendor' => 'required|string|max:255',
            'vendname' => 'required|string|max:255',
            'hidate' => 'required|date',
            'qty' => 'required|numeric|min:0',
            'unitid' => 'nullable|string|max:50',
            'amount' => 'required|numeric|min:0',
            'currencycode' => 'required|string|max:10',
            'exchangerate' => 'nullable|numeric|min:0',
            'remarks' => 'nullable|string',
            'location' => 'nullable|string|max:255',
        ];
    }

    public function messages(): array
    {
        return [
            'purchid.required' => 'Purchase ID is required',
            'itemid.required' => 'Item ID is required',
            'itemname.required' => 'Item name is required',
            'vendor.required' => 'Vendor is required',
            'vendname.required' => 'Vendor name is required',
            'hidate.required' => 'Receipt date is required',
            'hidate.date' => 'Receipt date must be a valid date',
            'qty.required' => 'Quantity is required',
            'qty.numeric' => 'Quantity must be a number',
            'qty.min' => 'Quantity must be greater than or equal to 0',
            'amount.required' => 'Amount is required',
            'amount.numeric' => 'Amount must be a number',
            'amount.min' => 'Amount must be greater than or equal to 0',
            'currencycode.required' => 'Currency code is required',
        ];
    }
}
