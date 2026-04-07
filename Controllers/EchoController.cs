using EchoMvcApp;
using Microsoft.AspNetCore.Mvc;

namespace EchoMvcApp.Controllers;

public class EchoController : Controller
{
    [HttpGet]
    public async Task Get()
    {
        Response.ContentType = "text/plain; charset=utf-8";
        await Response.WriteAsync("GET request received");
    }

    [HttpPost]
    public async Task Post()
    {
        Response.ContentType = "text/plain; charset=utf-8";
        await Response.WriteAsync("POST request received");
    }

    public async Task Headers()
    {
        Response.ContentType = "application/json; charset=utf-8";
        var headers = Request.Headers.ToDictionary(h => h.Key, h => h.Value.ToString());
        await Response.WriteAsJsonAsync(headers);
    }

    public async Task Query()
    {
        Response.ContentType = "application/json; charset=utf-8";
        var query = Request.Query.ToDictionary(q => q.Key, q => q.Value.ToString());
        await Response.WriteAsJsonAsync(query);
    }

    public async Task Body()
    {
        var body = await Request.ReadAsStringAsync();
        Response.ContentType = "text/plain; charset=utf-8";
        await Response.WriteAsync(body);
    }
}
