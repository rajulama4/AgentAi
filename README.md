# AutoAgent

A learning project: an agentic AI assistant for **Lakeshore Motors**, a fictional car maker and dealership.
Customers can ask about cars, prices, financing, parts and their own vehicle by web chat or by phone,
and the agent answers using live data.

## Structure

| Folder | What it is | Tech |
|---|---|---|
| `database/` | Schema and sample data | SQL Server |
| `api/` | REST API; the only part that talks to the database | ASP.NET Core, EF Core |
| `web/` | Customer website with a chat widget | ASP.NET Core |
| `agent/` | The AI agent: LLM, tools, voice | Python, FastAPI |

```
Customer (web / phone) --> web/ or Twilio --> agent/ (Python) --tools--> api/ (.NET) --> SQL Server
```

## Run it

1. **Database**: run `database/01_create_database.sql`, then `database/02_extend_database.sql` in SSMS.
2. **API**:
   ```powershell
   cd api
   dotnet run          # http://localhost:5080
   ```
   Test it with `api/AutoAgent.Api.http`.
3. **Web**: Lesson 3.
4. **Agent**: Lesson 4.

## Rules

- The agent never connects to the database directly. It only uses the API.
- Private customer data needs a verification token; there is no `customerId` parameter.
- Secrets never go in Git: `dotnet user-secrets` for .NET, a `.env` file for Python.
