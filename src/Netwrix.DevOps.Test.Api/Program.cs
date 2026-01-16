using Microsoft.EntityFrameworkCore;
using Netwrix.DevOps.Test.Api.Data;
using Netwrix.DevOps.Test.Api.Models;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddDbContext<NetwrixDevOpsTestDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddOpenApi();

var app = builder.Build();

// Configure the HTTP request pipeline
// Always map OpenAPI for documentation (both dev and production)
app.MapOpenApi();

app.UseHttpsRedirection();

// GET /products - Get all products
app.MapGet("/products", async (NetwrixDevOpsTestDbContext db) =>
{
    return await db.Products.ToListAsync();
})
.WithName("GetProducts")
.WithOpenApi();

// GET /products/{id} - Get product by ID
app.MapGet("/products/{id}", async (int id, NetwrixDevOpsTestDbContext db) =>
{
    var product = await db.Products.FindAsync(id);
    return product is not null ? Results.Ok(product) : Results.NotFound();
})
.WithName("GetProduct")
.WithOpenApi();

// POST /products - Create new product
app.MapPost("/products", async (Product product, NetwrixDevOpsTestDbContext db) =>
{
    product.CreatedAt = DateTime.UtcNow;
    db.Products.Add(product);
    await db.SaveChangesAsync();
    return Results.Created($"/products/{product.Id}", product);
})
.WithName("CreateProduct")
.WithOpenApi();

// PUT /products/{id} - Update existing product
app.MapPut("/products/{id}", async (int id, Product inputProduct, NetwrixDevOpsTestDbContext db) =>
{
    var product = await db.Products.FindAsync(id);
    if (product is null) return Results.NotFound();

    product.Name = inputProduct.Name;
    product.Description = inputProduct.Description;
    product.Price = inputProduct.Price;
    product.Stock = inputProduct.Stock;
    product.UpdatedAt = DateTime.UtcNow;

    await db.SaveChangesAsync();
    return Results.Ok(product);
})
.WithName("UpdateProduct")
.WithOpenApi();

// DELETE /products/{id} - Delete product
app.MapDelete("/products/{id}", async (int id, NetwrixDevOpsTestDbContext db) =>
{
    var product = await db.Products.FindAsync(id);
    if (product is null) return Results.NotFound();

    db.Products.Remove(product);
    await db.SaveChangesAsync();
    return Results.NoContent();
})
.WithName("DeleteProduct")
.WithOpenApi();

// Database initialization
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<NetwrixDevOpsTestDbContext>();
    db.Database.EnsureCreated();
}

app.Run();

// Make the Program class accessible to tests
public partial class Program { }
