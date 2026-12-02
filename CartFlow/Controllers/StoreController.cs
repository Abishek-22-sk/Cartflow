using System.Net;
using System.Net.Http.Headers;
using CartFlow.Model;
using CartFlow.Service;
using Microsoft.AspNetCore.Mvc;

namespace CartFlow.Controllers;

[ApiController]
[Route("api/store/data")]
public sealed class StoreController : ControllerBase
{
    private readonly GoogleDriveStoreService driveStore;

    public StoreController(GoogleDriveStoreService driveStore)
    {
        this.driveStore = driveStore;
    }

    [HttpGet]
    public async Task<ActionResult<StoreData>> Get(CancellationToken cancellationToken)
    {
        if (!TryGetAccessToken(out var accessToken))
        {
            return Unauthorized(new { message = "A Google Drive access token is required." });
        }

        try
        {
            return Ok(await driveStore.ReadAsync(accessToken, cancellationToken));
        }
        catch (GoogleDriveStoreException exception)
        {
            return DriveError(exception);
        }
    }

    [HttpPut]
    [RequestSizeLimit(10_000_000)]
    public async Task<IActionResult> Put([FromBody] StoreData data, CancellationToken cancellationToken)
    {
        if (!TryGetAccessToken(out var accessToken))
        {
            return Unauthorized(new { message = "A Google Drive access token is required." });
        }

        if (data.Products is null || data.Sales is null ||
            data.Products.Any(product => product is null ||
                string.IsNullOrWhiteSpace(product.Id) ||
                string.IsNullOrWhiteSpace(product.Name) ||
                string.IsNullOrWhiteSpace(product.Barcode) ||
                product.Price <= 0 ||
                product.Stock < 0))
        {
            return BadRequest(new { message = "Products and sales are required. Products need an ID, name, QR/barcode value, positive price, and non-negative stock." });
        }

        if (data.Products
            .GroupBy(product => product.Barcode.Trim(), StringComparer.OrdinalIgnoreCase)
            .Any(group => group.Count() > 1))
        {
            return BadRequest(new { message = "Each product must have a unique QR/barcode value." });
        }

        if (data.Sales.Any(sale => sale is null ||
                string.IsNullOrWhiteSpace(sale.Id) ||
                string.IsNullOrWhiteSpace(sale.CustomerName) ||
                string.IsNullOrWhiteSpace(sale.CustomerPhone) ||
                sale.Items is null ||
                sale.Items.Count == 0 ||
                sale.Items.Any(item => item is null || item.Quantity <= 0 || item.UnitPrice < 0)))
        {
            return BadRequest(new { message = "Sales need customer details and at least one valid item." });
        }

        try
        {
            await driveStore.WriteAsync(accessToken, data, cancellationToken);
            return NoContent();
        }
        catch (GoogleDriveStoreException exception)
        {
            return DriveError(exception);
        }
    }

    private bool TryGetAccessToken(out string accessToken)
    {
        accessToken = string.Empty;
        if (!AuthenticationHeaderValue.TryParse(Request.Headers.Authorization, out var authorization) ||
            !string.Equals(authorization.Scheme, "Bearer", StringComparison.OrdinalIgnoreCase) ||
            string.IsNullOrWhiteSpace(authorization.Parameter))
        {
            return false;
        }

        accessToken = authorization.Parameter;
        return true;
    }

    private ObjectResult DriveError(GoogleDriveStoreException exception)
    {
        var statusCode = exception.StatusCode == HttpStatusCode.Unauthorized
            ? StatusCodes.Status401Unauthorized
            : exception.StatusCode == HttpStatusCode.Forbidden
                ? StatusCodes.Status403Forbidden
                : StatusCodes.Status502BadGateway;
        return StatusCode(statusCode, new { message = exception.Message });
    }
}
