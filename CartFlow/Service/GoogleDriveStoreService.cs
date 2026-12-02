#nullable enable

using System.Net;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using CartFlow.Model;

namespace CartFlow.Service;

public sealed class GoogleDriveStoreService
{
    private const string StoreFileName = "CartFlow-Shop-Data.json";
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);
    private readonly HttpClient httpClient;

    public GoogleDriveStoreService(HttpClient httpClient)
    {
        this.httpClient = httpClient;
        this.httpClient.BaseAddress = new Uri("https://www.googleapis.com/");
    }

    public async Task<StoreData> ReadAsync(string accessToken, CancellationToken cancellationToken)
    {
        var fileId = await FindStoreFileIdAsync(accessToken, cancellationToken);
        if (fileId is null)
        {
            return new StoreData();
        }

        using var request = CreateRequest(HttpMethod.Get, $"drive/v3/files/{Uri.EscapeDataString(fileId)}?alt=media", accessToken);
        using var response = await httpClient.SendAsync(request, cancellationToken);
        await EnsureSuccessAsync(response, cancellationToken);
        var data = await response.Content.ReadFromJsonAsync<StoreData>(JsonOptions, cancellationToken);
        return data ?? throw new GoogleDriveStoreException(HttpStatusCode.BadGateway, "Google Drive returned an empty store file.");
    }

    public async Task WriteAsync(string accessToken, StoreData data, CancellationToken cancellationToken)
    {
        var fileId = await FindStoreFileIdAsync(accessToken, cancellationToken);
        if (fileId is null)
        {
            fileId = await CreateStoreFileAsync(accessToken, cancellationToken);
        }

        using var request = CreateRequest(
            HttpMethod.Patch,
            $"upload/drive/v3/files/{Uri.EscapeDataString(fileId)}?uploadType=media",
            accessToken);
        request.Content = new StringContent(JsonSerializer.Serialize(data, JsonOptions), Encoding.UTF8, "application/json");
        using var response = await httpClient.SendAsync(request, cancellationToken);
        await EnsureSuccessAsync(response, cancellationToken);
    }

    private async Task<string?> FindStoreFileIdAsync(string accessToken, CancellationToken cancellationToken)
    {
        var query = Uri.EscapeDataString($"name = '{StoreFileName}' and trashed = false");
        using var request = CreateRequest(
            HttpMethod.Get,
            $"drive/v3/files?q={query}&spaces=drive&pageSize=1&fields=files(id,name)",
            accessToken);
        using var response = await httpClient.SendAsync(request, cancellationToken);
        await EnsureSuccessAsync(response, cancellationToken);

        using var document = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync(cancellationToken), cancellationToken: cancellationToken);
        var files = document.RootElement.GetProperty("files");
        return files.GetArrayLength() == 0 ? null : files[0].GetProperty("id").GetString();
    }

    private async Task<string> CreateStoreFileAsync(string accessToken, CancellationToken cancellationToken)
    {
        using var request = CreateRequest(HttpMethod.Post, "drive/v3/files", accessToken);
        request.Content = JsonContent.Create(new { name = StoreFileName, mimeType = "application/json" });
        using var response = await httpClient.SendAsync(request, cancellationToken);
        await EnsureSuccessAsync(response, cancellationToken);

        using var document = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync(cancellationToken), cancellationToken: cancellationToken);
        return document.RootElement.GetProperty("id").GetString()
            ?? throw new GoogleDriveStoreException(HttpStatusCode.BadGateway, "Google Drive did not return the new store file ID.");
    }

    private static HttpRequestMessage CreateRequest(HttpMethod method, string uri, string accessToken)
    {
        var request = new HttpRequestMessage(method, uri);
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        return request;
    }

    private static async Task EnsureSuccessAsync(HttpResponseMessage response, CancellationToken cancellationToken)
    {
        if (response.IsSuccessStatusCode)
        {
            return;
        }

        var googleMessage = await response.Content.ReadAsStringAsync(cancellationToken);
        var message = string.IsNullOrWhiteSpace(googleMessage)
            ? $"Google Drive returned {(int)response.StatusCode}."
            : $"Google Drive request failed: {googleMessage}";
        throw new GoogleDriveStoreException(response.StatusCode, message);
    }
}

public sealed class GoogleDriveStoreException : Exception
{
    public GoogleDriveStoreException(HttpStatusCode statusCode, string message) : base(message)
    {
        StatusCode = statusCode;
    }

    public HttpStatusCode StatusCode { get; }
}
