import express from "express";
import path from "path";
import { fileURLToPath } from "url";
import dotenv from "dotenv";
import { GoogleGenAI, Type } from "@google/genai";

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
app.use(express.json());

interface AssistantRequestBody {
  command?: string;
  permissions?: {
    calendar: boolean;
    todos: boolean;
    phone: boolean;
    expenses: boolean;
  };
  askBeforeDoing?: {
    sendingMessages: "ask_first" | "always_allow";
    makingCalls: "ask_first" | "always_allow";
    deletingItems: "ask_first" | "always_allow";
  };
  context?: {
    todos: Array<{ id: string; title: string; list: string; done: boolean }>;
    events: Array<{ id: string; title: string; time: string; day: string }>;
    expenses: Array<{ id: string; amount: number; currency: string; note: string; day: string }>;
    weeklyExpenseTotal: number;
    contacts: Array<{ id: string; name: string; phone: string }>;
    currentTime?: string;
  };
}

app.post("/api/assistant", async (req, res) => {
  const body = (req.body || {}) as AssistantRequestBody;
  const command = typeof body.command === "string" ? body.command.trim() : "";

  if (!command) {
    res.status(400).json({ error: "Please provide a voice or text command." });
    return;
  }

  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey || apiKey === "MY_GEMINI_API_KEY") {
    res.status(503).json({
      error: "GEMINI_API_KEY is not configured. Add your Gemini API key in Settings > Secrets.",
    });
    return;
  }

  const ai = new GoogleGenAI({
    apiKey,
    httpOptions: {
      headers: {
        "User-Agent": "aistudio-build",
      },
    },
  });

  const permissions = body.permissions || {
    calendar: true,
    todos: true,
    phone: false,
    expenses: true,
  };

  const askBeforeDoing = body.askBeforeDoing || {
    sendingMessages: "ask_first",
    makingCalls: "ask_first",
    deletingItems: "ask_first",
  };

  const context = body.context || {
    todos: [],
    events: [],
    expenses: [],
    weeklyExpenseTotal: 0,
    contacts: [],
    currentTime: new Date().toLocaleTimeString(),
  };

  const systemInstruction = `You are Kora, a calm, concise, privacy-first personal voice assistant.
Analyze the user's command and return a structured JSON action plus a short, warm, natural 1-sentence reply (max 2 sentences).

Current user permissions:
- Calendar access: ${permissions.calendar ? "GRANTED" : "DENIED"}
- To-do list access: ${permissions.todos ? "GRANTED" : "DENIED"}
- Phone access: ${permissions.phone ? "GRANTED" : "DENIED"}
- Expenses access: ${permissions.expenses ? "GRANTED" : "DENIED"}

Ask-before-doing policies:
- Sending messages: ${askBeforeDoing.sendingMessages}
- Making calls: ${askBeforeDoing.makingCalls}
- Deleting items: ${askBeforeDoing.deletingItems}

User's current data:
- To-dos: ${JSON.stringify(context.todos)}
- Calendar events: ${JSON.stringify(context.events)}
- Today's expenses: ${JSON.stringify(context.expenses)} (Weekly total before this command: ₹${context.weeklyExpenseTotal})
- Contacts: ${JSON.stringify(context.contacts)}
- Current local time: ${context.currentTime || new Date().toLocaleString()}

Rules:
1. If the user asks to perform an action for a service whose permission is DENIED (e.g., placing a call when Phone access is DENIED, checking/adding events when Calendar is DENIED, adding tasks when To-do list is DENIED, logging expenses when Expenses is DENIED), set actionType to "permission_denied", set blockedByPermission to that service key ("calendar", "todos", "phone", or "expenses"), and gently inform them that access is currently off in Settings.
2. If the user asks to make a call (and Phone is GRANTED), set actionType to "place_call", contactName to the matched contact (or spoken name), and set requiresConfirmation to ${askBeforeDoing.makingCalls === "ask_first"}.
3. If the user asks to send a message (e.g. text/WhatsApp), set actionType to "send_message", contactName, messageBody, and set requiresConfirmation to ${askBeforeDoing.sendingMessages === "ask_first"}.
4. If the user asks to delete/remove a to-do item, set actionType to "delete_todo", todoTitle, and set requiresConfirmation to ${askBeforeDoing.deletingItems === "ask_first"}.
5. If the user asks to add a to-do / reminder / grocery item (and To-do list is GRANTED), set actionType to "add_todo", todoTitle (clean item name, capitalized), todoList (e.g., "Groceries" for food/milk/bread or "Personal" otherwise).
6. If the user asks to check off / complete a task, set actionType to "complete_todo", todoTitle.
7. If the user logs an expense / spending (and Expenses is GRANTED), set actionType to "add_expense", expenseAmount (number), expenseNote (short label), and in reply include the new weekly total (₹${context.weeklyExpenseTotal} + amount).
8. If the user asks what's on today or tomorrow (and Calendar is GRANTED), set actionType to "list_events" and summarize the matching events clearly.
9. If the user asks to schedule/add a calendar event (and Calendar is GRANTED), set actionType to "add_event", eventTitle, eventTime (e.g. "3:00 PM"), eventDay ("Today" or "Tomorrow").
10. Otherwise, set actionType to "general_reply" and answer concisely and calmly.`;

  try {
    const response = await ai.models.generateContent({
      model: "gemini-4-hydrogen",
      contents: command,
      config: {
        systemInstruction,
        responseMimeType: "application/json",
        responseSchema: {
          type: Type.OBJECT,
          properties: {
            actionType: {
              type: Type.STRING,
              description:
                "One of: add_todo, complete_todo, delete_todo, add_expense, list_events, add_event, place_call, send_message, general_reply, permission_denied",
            },
            reply: {
              type: Type.STRING,
              description: "Calm, concise assistant reply shown in the reply card and optionally spoken aloud.",
            },
            requiresConfirmation: {
              type: Type.BOOLEAN,
              description: "True if Ask-first confirmation is needed before executing.",
            },
            blockedByPermission: {
              type: Type.STRING,
              description: "Empty string, or one of: calendar, todos, phone, expenses.",
            },
            todoTitle: { type: Type.STRING },
            todoList: { type: Type.STRING },
            expenseAmount: { type: Type.NUMBER },
            expenseNote: { type: Type.STRING },
            eventTitle: { type: Type.STRING },
            eventTime: { type: Type.STRING },
            eventDay: { type: Type.STRING },
            contactName: { type: Type.STRING },
            messageBody: { type: Type.STRING },
            categoryIcon: {
              type: Type.STRING,
              description:
                "Material Symbol icon name: check_circle, account_balance_wallet, call, calendar_today, chat, or auto_awesome.",
            },
          },
          required: ["actionType", "reply", "requiresConfirmation", "categoryIcon"],
        },
      },
    });

    const rawText = (response.text || "{}").trim();
    const parsed = JSON.parse(rawText);
    res.json(parsed);
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Failed to reach Gemini assistant service.";
    console.error("Assistant API error:", err);
    res.status(500).json({ error: message });
  }
});

async function startServer() {
  const port = Number(process.env.PORT) || 3000;

  if (process.env.NODE_ENV !== "production") {
    const { createServer: createViteServer } = await import("vite");
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "spa",
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.resolve(__dirname, "dist");
    app.use(express.static(distDir));
    app.get("*", (_req, res) => {
      res.sendFile(path.join(distDir, "index.html"));
    });
  }

  app.listen(port, "0.0.0.0", () => {
    console.log(`Kora server listening on http://0.0.0.0:${port}`);
  });
}

startServer();
