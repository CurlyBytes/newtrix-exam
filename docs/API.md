# API Reference

## Product Model

```csharp
public class Product
{
    public int Id { get; set; }
    public string Name { get; set; }
    public string? Description { get; set; }
    public decimal Price { get; set; }
    public int Stock { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}
```

### Field Descriptions
- **Id**: Unique identifier (auto-generated)
- **Name**: Product name (required, max 200 characters)
- **Description**: Product description (optional, max 1000 characters)
- **Price**: Product price (decimal with 2 decimal places)
- **Stock**: Available quantity
- **CreatedAt**: Timestamp when created (auto-generated)
- **UpdatedAt**: Timestamp when last updated (auto-updated)

## Endpoints

### GET /products
Returns all products.

**Response**: `200 OK`
```json
[
  {
    "id": 1,
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 1299.99,
    "stock": 15,
    "createdAt": "2026-01-16T10:00:00Z",
    "updatedAt": null
  }
]
```

### GET /products/{id}
Returns a specific product by ID.

**Parameters**:
- `id` (path): Product ID

**Response**: `200 OK` or `404 Not Found`
```json
{
  "id": 1,
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 1299.99,
  "stock": 15,
  "createdAt": "2026-01-16T10:00:00Z",
  "updatedAt": null
}
```

### POST /products
Creates a new product.

**Request Body**:
```json
{
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 1299.99,
  "stock": 15
}
```

**Response**: `201 Created`
```json
{
  "id": 1,
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 1299.99,
  "stock": 15,
  "createdAt": "2026-01-16T10:00:00Z",
  "updatedAt": null
}
```

**Headers**:
- `Location`: `/products/1`

### PUT /products/{id}
Updates an existing product.

**Parameters**:
- `id` (path): Product ID

**Request Body**:
```json
{
  "name": "Updated Laptop",
  "description": "Premium laptop",
  "price": 1499.99,
  "stock": 10
}
```

**Response**: `200 OK` or `404 Not Found`
```json
{
  "id": 1,
  "name": "Updated Laptop",
  "description": "Premium laptop",
  "price": 1499.99,
  "stock": 10,
  "createdAt": "2026-01-16T10:00:00Z",
  "updatedAt": "2026-01-16T11:00:00Z"
}
```

### DELETE /products/{id}
Deletes a product.

**Parameters**:
- `id` (path): Product ID

**Response**: `204 No Content` or `404 Not Found`

## Error Responses

### 404 Not Found
```json
{
  "type": "https://tools.ietf.org/html/rfc7231#section-6.5.4",
  "title": "Not Found",
  "status": 404
}
```

## Rate Limiting
Currently no rate limiting is implemented. Consider adding rate limiting middleware for production use.

## Pagination
Currently, the GET /products endpoint returns all products. For production, implement pagination:
- Add query parameters: `?page=1&pageSize=20`
- Return metadata: total count, page number, page size
