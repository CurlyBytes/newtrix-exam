using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Netwrix.DevOps.Test.Api.Data;
using Netwrix.DevOps.Test.Api.Models;
using System.Net;
using System.Net.Http.Json;
using Xunit;

namespace Netwrix.DevOps.Test.Api.Tests;

public class ProductApiTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;
    private readonly WebApplicationFactory<Program> _factory;

    public ProductApiTests(WebApplicationFactory<Program> factory)
    {
        _factory = factory.WithWebHostBuilder(builder =>
        {
            builder.ConfigureServices(services =>
            {
                // Remove the existing DbContext registrations completely
                var descriptor = services.FirstOrDefault(d => d.ServiceType == typeof(DbContextOptions<NetwrixDevOpsTestDbContext>));
                if (descriptor != null)
                    services.Remove(descriptor);

                // Remove all other DbContextOptions
                var allDescriptors = services.Where(d => d.ServiceType.Name.Contains("DbContextOptions")).ToList();
                foreach (var d in allDescriptors)
                    services.Remove(d);

                // Add in-memory database for testing
                services.AddDbContext<NetwrixDevOpsTestDbContext>(options =>
                {
                    options.UseInMemoryDatabase("TestDb");
                }, ServiceLifetime.Singleton);

                // Initialize the database after service provider is built
                var sp = services.BuildServiceProvider();
                using var scope = sp.CreateScope();
                var db = scope.ServiceProvider.GetRequiredService<NetwrixDevOpsTestDbContext>();
                db.Database.EnsureCreated();
            });
        });

        _client = _factory.CreateClient();
    }

    [Fact]
    public async Task GetProducts_ReturnsEmptyList_WhenNoProducts()
    {
        // Act
        var response = await _client.GetAsync("/products");

        // Assert
        response.EnsureSuccessStatusCode();
        var products = await response.Content.ReadFromJsonAsync<List<Product>>();
        Assert.NotNull(products);
        Assert.Empty(products);
    }

    [Fact]
    public async Task CreateProduct_ReturnsCreatedProduct()
    {
        // Arrange
        var newProduct = new Product
        {
            Name = "Test Product",
            Description = "Test Description",
            Price = 99.99m,
            Stock = 10
        };

        // Act
        var response = await _client.PostAsJsonAsync("/products", newProduct);

        // Assert
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var createdProduct = await response.Content.ReadFromJsonAsync<Product>();
        Assert.NotNull(createdProduct);
        Assert.Equal(newProduct.Name, createdProduct.Name);
        Assert.Equal(newProduct.Price, createdProduct.Price);
        Assert.True(createdProduct.Id > 0);
    }

    [Fact]
    public async Task GetProduct_ReturnsProduct_WhenProductExists()
    {
        // Arrange
        var newProduct = new Product
        {
            Name = "Test Product",
            Description = "Test Description",
            Price = 99.99m,
            Stock = 10
        };
        var createResponse = await _client.PostAsJsonAsync("/products", newProduct);
        var createdProduct = await createResponse.Content.ReadFromJsonAsync<Product>();

        // Act
        var response = await _client.GetAsync($"/products/{createdProduct!.Id}");

        // Assert
        response.EnsureSuccessStatusCode();
        var product = await response.Content.ReadFromJsonAsync<Product>();
        Assert.NotNull(product);
        Assert.Equal(createdProduct.Id, product.Id);
        Assert.Equal(createdProduct.Name, product.Name);
    }

    [Fact]
    public async Task GetProduct_ReturnsNotFound_WhenProductDoesNotExist()
    {
        // Act
        var response = await _client.GetAsync("/products/9999");

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task UpdateProduct_UpdatesProduct_WhenProductExists()
    {
        // Arrange
        var newProduct = new Product
        {
            Name = "Original Product",
            Description = "Original Description",
            Price = 50.00m,
            Stock = 5
        };
        var createResponse = await _client.PostAsJsonAsync("/products", newProduct);
        var createdProduct = await createResponse.Content.ReadFromJsonAsync<Product>();

        var updatedProduct = new Product
        {
            Name = "Updated Product",
            Description = "Updated Description",
            Price = 75.00m,
            Stock = 15
        };

        // Act
        var response = await _client.PutAsJsonAsync($"/products/{createdProduct!.Id}", updatedProduct);

        // Assert
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<Product>();
        Assert.NotNull(result);
        Assert.Equal(updatedProduct.Name, result.Name);
        Assert.Equal(updatedProduct.Price, result.Price);
        Assert.Equal(updatedProduct.Stock, result.Stock);
    }

    [Fact]
    public async Task UpdateProduct_ReturnsNotFound_WhenProductDoesNotExist()
    {
        // Arrange
        var updatedProduct = new Product
        {
            Name = "Updated Product",
            Description = "Updated Description",
            Price = 75.00m,
            Stock = 15
        };

        // Act
        var response = await _client.PutAsJsonAsync("/products/9999", updatedProduct);

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task DeleteProduct_DeletesProduct_WhenProductExists()
    {
        // Arrange
        var newProduct = new Product
        {
            Name = "Product to Delete",
            Description = "Will be deleted",
            Price = 25.00m,
            Stock = 3
        };
        var createResponse = await _client.PostAsJsonAsync("/products", newProduct);
        var createdProduct = await createResponse.Content.ReadFromJsonAsync<Product>();

        // Act
        var deleteResponse = await _client.DeleteAsync($"/products/{createdProduct!.Id}");

        // Assert
        Assert.Equal(HttpStatusCode.NoContent, deleteResponse.StatusCode);

        // Verify deletion
        var getResponse = await _client.GetAsync($"/products/{createdProduct.Id}");
        Assert.Equal(HttpStatusCode.NotFound, getResponse.StatusCode);
    }

    [Fact]
    public async Task DeleteProduct_ReturnsNotFound_WhenProductDoesNotExist()
    {
        // Act
        var response = await _client.DeleteAsync("/products/9999");

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task GetProducts_ReturnsAllProducts_WhenMultipleProductsExist()
    {
        // Arrange
        var products = new[]
        {
            new Product { Name = "Product 1", Description = "Desc 1", Price = 10.00m, Stock = 1 },
            new Product { Name = "Product 2", Description = "Desc 2", Price = 20.00m, Stock = 2 },
            new Product { Name = "Product 3", Description = "Desc 3", Price = 30.00m, Stock = 3 }
        };

        foreach (var product in products)
        {
            await _client.PostAsJsonAsync("/products", product);
        }

        // Act
        var response = await _client.GetAsync("/products");

        // Assert
        response.EnsureSuccessStatusCode();
        var returnedProducts = await response.Content.ReadFromJsonAsync<List<Product>>();
        Assert.NotNull(returnedProducts);
        Assert.True(returnedProducts.Count >= 3);
    }
}
