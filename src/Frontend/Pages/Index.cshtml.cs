using System.Text.Json;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace Frontend.Pages;

public class IndexModel : PageModel
{
    private readonly IHttpClientFactory _httpClientFactory;

    public string? GreetingMessage { get; set; }
    public string? GreetingTimestamp { get; set; }
    public string? ErrorMessage { get; set; }

    public IndexModel(IHttpClientFactory httpClientFactory)
    {
        _httpClientFactory = httpClientFactory;
    }

    public async Task OnGetAsync()
    {
        try
        {
            var client = _httpClientFactory.CreateClient("BackendApi");
            var response = await client.GetAsync("/api/greeting");
            response.EnsureSuccessStatusCode();

            var json = await response.Content.ReadFromJsonAsync<JsonElement>();
            GreetingMessage = json.GetProperty("message").GetString();
            GreetingTimestamp = json.GetProperty("timestamp").GetString();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to reach backend: {ex.Message}";
        }
    }
}
