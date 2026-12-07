export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const headers = { "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff" };
    if (request.method !== "GET" || url.pathname !== "/health") {
      return Response.json({ erro: "Rota indisponível" }, { status: 404, headers });
    }
    try {
      const row = await env.DB.prepare("SELECT 1 AS ok").first();
      if (row?.ok !== 1) throw new Error("D1 indisponível");
      return Response.json({ status: "ok", banco: "D1" }, { headers });
    } catch {
      return Response.json({ status: "indisponível" }, { status: 503, headers });
    }
  }
};
