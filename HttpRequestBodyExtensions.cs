using System.Text;
using Microsoft.Net.Http.Headers;

namespace EchoMvcApp;

internal static class HttpRequestBodyExtensions
{
    public static async Task<string> ReadAsStringAsync(this HttpRequest request, CancellationToken cancellationToken = default)
    {
        request.EnableBuffering();
        request.Body.Position = 0;
        var encoding = Encoding.UTF8;
        var contentType = request.ContentType;
        if (!string.IsNullOrEmpty(contentType)
            && MediaTypeHeaderValue.TryParse(contentType, out var media)
            && media.Charset.Length > 0)
        {
            var charsetName = media.Charset.ToString().Trim('"');
            if (!string.IsNullOrEmpty(charsetName))
            {
                try
                {
                    encoding = Encoding.GetEncoding(charsetName);
                }
                catch (ArgumentException)
                {
                }
            }
        }

        using var reader = new StreamReader(request.Body, encoding, detectEncodingFromByteOrderMarks: false, leaveOpen: true);
        return await reader.ReadToEndAsync(cancellationToken);
    }
}
