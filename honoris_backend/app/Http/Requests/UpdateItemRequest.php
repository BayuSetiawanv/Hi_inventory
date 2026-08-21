<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateItemRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'itemname' => 'sometimes|required|string|max:255',
            'customer' => 'sometimes|required|string|max:255',
            'warehouse' => 'sometimes|required|string|max:255',
            'description' => 'nullable|string|max:1000',
            'unit' => 'nullable|string|max:50',
            'price' => 'nullable|numeric|min:0',
            'category' => 'nullable|string|max:255',
            'brand' => 'nullable|string|max:255',
            'status' => 'nullable|in:active,inactive',
        ];
    }

    /**
     * Get custom error messages for validator errors.
     */
    public function messages(): array
    {
        return [
            'itemname.required' => 'Item name is required',
            'itemname.max' => 'Item name cannot exceed 255 characters',
            'customer.required' => 'Customer is required',
            'customer.max' => 'Customer name cannot exceed 255 characters',
            'warehouse.required' => 'Warehouse is required',
            'warehouse.max' => 'Warehouse name cannot exceed 255 characters',
            'price.numeric' => 'Price must be a valid number',
            'price.min' => 'Price cannot be negative',
            'status.in' => 'Status must be either active or inactive',
        ];
    }
}
