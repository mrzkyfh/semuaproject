// Cloudflare Pages _worker.js for Next.js
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    
    // Serve static files from .next/static
    if (url.pathname.startsWith('/_next/static/')) {
      return env.ASSETS.fetch(request);
    }
    
    // Serve other static assets
    if (url.pathname.match(/\.(ico|png|jpg|jpeg|svg|css|js|json|woff|woff2)$/)) {
      return env.ASSETS.fetch(request);
    }
    
    // For all other requests, serve index.html (SPA fallback)
    const response = await env.ASSETS.fetch(new URL('/index.html', request.url));
    
    // Return with proper headers
    return new Response(response.body, {
      ...response,
      headers: {
        ...response.headers,
        'Content-Type': 'text/html;charset=UTF-8',
      },
    });
  },
};
