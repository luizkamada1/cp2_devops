using Microsoft.EntityFrameworkCore;
using Microsoft.OpenApi.Models;
using DimDim.Api.Data;
using DimDim.Api.Models;

var builder = WebApplication.CreateBuilder(args);

// Add services
builder.Services.AddDbContext<AppDbContext>(opt =>
{
    var cs = builder.Configuration.GetConnectionString("DefaultConnection")
             ?? builder.Configuration["DefaultConnection"];
    opt.UseSqlServer(cs);
});
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo { Title = "DimDim API", Version = "v1" });
});

var app = builder.Build();

// Swagger
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}
else
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.MapGet("/", () => Results.Redirect("/swagger"));

// Clientes
app.MapGet("/clientes", async (AppDbContext db) => await db.Clientes.AsNoTracking().ToListAsync());

app.MapGet("/clientes/{id:int}", async (int id, AppDbContext db) =>
{
    var c = await db.Clientes.FindAsync(id);
    return c is null ? Results.NotFound() : Results.Ok(c);
});

app.MapPost("/clientes", async (Cliente input, AppDbContext db) =>
{
    db.Clientes.Add(input);
    await db.SaveChangesAsync();
    return Results.Created($"/clientes/{input.Id}", input);
});

app.MapPut("/clientes/{id:int}", async (int id, Cliente update, AppDbContext db) =>
{
    var c = await db.Clientes.FindAsync(id);
    if (c is null) return Results.NotFound();
    c.Nome = update.Nome;
    c.Email = update.Email;
    c.Telefone = update.Telefone;
    await db.SaveChangesAsync();
    return Results.Ok(c);
});

app.MapDelete("/clientes/{id:int}", async (int id, AppDbContext db) =>
{
    var c = await db.Clientes.FindAsync(id);
    if (c is null) return Results.NotFound();
    db.Clientes.Remove(c);
    await db.SaveChangesAsync();
    return Results.NoContent();
});

// Contas
app.MapGet("/contas", async (AppDbContext db) => await db.Contas.AsNoTracking().ToListAsync());

app.MapGet("/clientes/{clienteId:int}/contas", async (int clienteId, AppDbContext db) =>
{
    var cliente = await db.Clientes.AsNoTracking().FirstOrDefaultAsync(x => x.Id == clienteId);
    if (cliente is null) return Results.NotFound();
    var contas = await db.Contas.AsNoTracking().Where(c => c.ClienteId == clienteId).ToListAsync();
    return Results.Ok(contas);
});

app.MapPost("/contas", async (Conta input, AppDbContext db) =>
{
    var clienteExists = await db.Clientes.AnyAsync(c => c.Id == input.ClienteId);
    if (!clienteExists) return Results.BadRequest(new { error = "ClienteId inválido" });
    db.Contas.Add(input);
    await db.SaveChangesAsync();
    return Results.Created($"/contas/{input.Id}", input);
});

app.MapPut("/contas/{id:int}/saldo", async (int id, decimal novoSaldo, AppDbContext db) =>
{
    var conta = await db.Contas.FindAsync(id);
    if (conta is null) return Results.NotFound();
    conta.Saldo = novoSaldo;
    await db.SaveChangesAsync();
    return Results.Ok(conta);
});

app.MapDelete("/contas/{id:int}", async (int id, AppDbContext db) =>
{
    var conta = await db.Contas.FindAsync(id);
    if (conta is null) return Results.NotFound();
    db.Contas.Remove(conta);
    await db.SaveChangesAsync();
    return Results.NoContent();
});

app.Run();

