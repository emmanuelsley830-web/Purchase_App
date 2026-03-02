import { useState, useEffect, useRef } from "react";

const AppColors = {
  primary: "#1A1A2E",
  accent: "#0F3460",
  gold: "#E94560",
  success: "#10B981",
  error: "#EF4444",
  warning: "#F59E0B",
  textSecondary: "#6B7280",
};

const formatCurrency = (n) =>
  new Intl.NumberFormat("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 }).format(n || 0);

const formatDate = (d) => {
  const days = ["SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"];
  const dt = d instanceof Date ? d : new Date(d);
  const dd = String(dt.getDate()).padStart(2, "0");
  const mm = String(dt.getMonth() + 1).padStart(2, "0");
  const yyyy = dt.getFullYear();
  return `${days[dt.getDay()]} ${dd}/${mm}/${yyyy}`;
};

const formatTimestamp = (d) => {
  const dt = new Date(d);
  return dt.toLocaleString("en-GB", {
    day: "2-digit", month: "2-digit", year: "numeric",
    hour: "2-digit", minute: "2-digit", second: "2-digit",
  });
};

let nextId = 1;
const uid = () => nextId++;

// ─── Auth Screen ─────────────────────────────────────────────────────────────
function AuthScreen({ onSuccess }) {
  const [state, setState] = useState("idle"); // idle | loading | error
  const [logs, setLogs] = useState([]);

  const handleAuth = () => {
    setState("loading");
    setTimeout(() => {
      setState("idle");
      setLogs(prev => [...prev, { id: uid(), action: "Auth success", timestamp: new Date() }]);
      onSuccess(logs);
    }, 1600);
  };

  return (
    <div style={{
      minHeight: "100vh",
      background: `linear-gradient(135deg, ${AppColors.primary} 0%, ${AppColors.accent} 100%)`,
      display: "flex", alignItems: "center", justifyContent: "center",
      fontFamily: "'Segoe UI', system-ui, sans-serif",
    }}>
      <div style={{ textAlign: "center", animation: "fadeSlideUp 0.8s ease both" }}>
        <style>{`
          @keyframes fadeSlideUp {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
          }
          @keyframes pulse {
            0%, 100% { transform: scale(1); opacity: 1; }
            50% { transform: scale(1.1); opacity: 0.7; }
          }
          @keyframes spin {
            to { transform: rotate(360deg); }
          }
          @keyframes shimmer {
            0% { background-position: -200% center; }
            100% { background-position: 200% center; }
          }
        `}</style>

        {/* Icon */}
        <div style={{
          width: 100, height: 100,
          background: "rgba(255,255,255,0.1)",
          borderRadius: 28,
          border: "1.5px solid rgba(255,255,255,0.2)",
          display: "flex", alignItems: "center", justifyContent: "center",
          margin: "0 auto 28px",
          fontSize: 48,
        }}>🛍️</div>

        <div style={{ color: "white", fontSize: 32, fontWeight: 700, letterSpacing: "1.5px", marginBottom: 4 }}>
          AutoKabely
        </div>
        <div style={{ color: AppColors.gold, fontSize: 11, fontWeight: 600, letterSpacing: "6px", marginBottom: 52 }}>
          PURCHASE
        </div>

        <div style={{ color: "rgba(255,255,255,0.6)", fontSize: 15, marginBottom: 24 }}>
          Secure Access
        </div>

        {/* Fingerprint button */}
        <button
          onClick={handleAuth}
          disabled={state === "loading"}
          style={{
            width: 84, height: 84,
            borderRadius: "50%",
            background: state === "loading" ? "rgba(255,255,255,0.05)" : "rgba(255,255,255,0.12)",
            border: "2px solid rgba(255,255,255,0.25)",
            cursor: state === "loading" ? "default" : "pointer",
            display: "flex", alignItems: "center", justifyContent: "center",
            margin: "0 auto 16px",
            fontSize: 42,
            animation: state === "loading" ? "pulse 1s ease infinite" : "none",
            transition: "all 0.2s",
          }}
        >
          {state === "loading"
            ? <div style={{ width: 28, height: 28, border: "2.5px solid rgba(255,255,255,0.3)", borderTopColor: "white", borderRadius: "50%", animation: "spin 0.8s linear infinite" }} />
            : "👆"}
        </button>

        <div style={{ color: "rgba(255,255,255,0.45)", fontSize: 13 }}>
          Tap to authenticate
        </div>
      </div>
    </div>
  );
}

// ─── Dashboard ────────────────────────────────────────────────────────────────
function Dashboard({ onNavigate }) {
  const cards = [
    { key: "create", icon: "🛒", label: "Create Purchase", sub: "Record new items", delay: 0 },
    { key: "view", icon: "🧾", label: "View Purchases", sub: "Browse & manage records", delay: 100 },
    { key: "logs", icon: "📋", label: "Log Track", sub: "Activity history", delay: 200 },
  ];

  return (
    <div style={{ padding: "32px 24px", maxWidth: 540, margin: "0 auto" }}>
      <div style={{ marginBottom: 48 }}>
        <div style={{ fontSize: 28, fontWeight: 700, color: AppColors.primary }}>AutoKabely</div>
        <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: "4px", color: AppColors.textSecondary }}>
          PURCHASE TRACKER
        </div>
      </div>

      <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
        {cards.map(c => (
          <DashCard key={c.key} {...c} onClick={() => onNavigate(c.key)} />
        ))}
      </div>
    </div>
  );
}

function DashCard({ icon, label, sub, delay, onClick }) {
  const [visible, setVisible] = useState(false);
  useEffect(() => {
    setTimeout(() => setVisible(true), delay);
  }, [delay]);

  return (
    <button
      onClick={onClick}
      style={{
        display: "flex", alignItems: "center", gap: 20,
        padding: "24px 20px",
        background: `linear-gradient(135deg, ${AppColors.primary} 0%, ${AppColors.accent} 100%)`,
        borderRadius: 20,
        border: "none", cursor: "pointer",
        boxShadow: "0 8px 24px rgba(15,52,96,0.3)",
        opacity: visible ? 1 : 0,
        transform: visible ? "translateY(0)" : "translateY(20px)",
        transition: "all 0.5s cubic-bezier(0.34,1.56,0.64,1)",
        textAlign: "left",
      }}
    >
      <div style={{
        width: 56, height: 56,
        background: "rgba(255,255,255,0.12)",
        borderRadius: 14,
        display: "flex", alignItems: "center", justifyContent: "center",
        fontSize: 26, flexShrink: 0,
      }}>{icon}</div>
      <div style={{ flex: 1 }}>
        <div style={{ color: "white", fontSize: 18, fontWeight: 600, marginBottom: 4 }}>{label}</div>
        <div style={{ color: "rgba(255,255,255,0.55)", fontSize: 13 }}>{sub}</div>
      </div>
      <div style={{ color: "rgba(255,255,255,0.35)", fontSize: 18 }}>›</div>
    </button>
  );
}

// ─── Create Purchase ──────────────────────────────────────────────────────────
function CreatePurchase({ onBack, onSave, initialPurchase }) {
  const isEdit = !!initialPurchase;
  const [rows, setRows] = useState(
    isEdit
      ? initialPurchase.items.map(i => ({ id: uid(), articleName: i.articleName, qty: i.quantity, price: i.purchasePrice }))
      : [{ id: uid(), articleName: "", qty: "", price: "" }]
  );
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);
  const [saved, setSaved] = useState(false);

  const overallTotal = rows.reduce((s, r) => s + (parseFloat(r.qty) || 0) * (parseFloat(r.price) || 0), 0);

  const addRow = () => setRows(prev => [...prev, { id: uid(), articleName: "", qty: "", price: "" }]);

  const update = (id, field, val) =>
    setRows(prev => prev.map(r => r.id === id ? { ...r, [field]: val } : r));

  const deleteRow = (id) => setRows(prev => prev.filter(r => r.id !== id));

  const validate = () => {
    if (!rows.length) return "Add at least one item.";
    for (const r of rows) {
      if (!r.articleName.trim()) return "All rows must have an article name.";
      if (!(parseFloat(r.qty) > 0)) return "Quantity must be greater than 0.";
      if (!(parseFloat(r.price) > 0)) return "Price must be greater than 0.";
    }
    return null;
  };

  const save = () => {
    const err = validate();
    if (err) { setError(err); return; }
    setError("");
    setSaving(true);
    setTimeout(() => {
      const purchase = {
        id: isEdit ? initialPurchase.id : uid(),
        date: isEdit ? initialPurchase.date : new Date(),
        items: rows.map(r => ({
          id: uid(),
          articleName: r.articleName,
          quantity: parseFloat(r.qty),
          purchasePrice: parseFloat(r.price),
          totalPrice: (parseFloat(r.qty) || 0) * (parseFloat(r.price) || 0),
        })),
        overallTotal,
      };
      onSave(purchase, isEdit ? "update" : "create");
      setSaving(false);
      setSaved(true);
      if (!isEdit) {
        setRows([{ id: uid(), articleName: "", qty: "", price: "" }]);
      }
      setTimeout(() => setSaved(false), 3000);
    }, 800);
  };

  const now = isEdit ? initialPurchase.date : new Date();

  return (
    <div style={{ display: "flex", flexDirection: "column", height: "100vh", background: "#f8f9fa" }}>
      {/* Header */}
      <div style={{
        background: AppColors.primary,
        padding: "16px 20px 20px",
        color: "white",
      }}>
        <div style={{ display: "flex", alignItems: "center", gap: 12, marginBottom: 16 }}>
          <button onClick={onBack} style={{ background: "none", border: "none", color: "white", cursor: "pointer", fontSize: 22, padding: 0 }}>‹</button>
          <span style={{ fontWeight: 600, fontSize: 17 }}>AutoKabely Purchase</span>
        </div>
        <div style={{ fontWeight: 700, fontSize: 17 }}>{formatDate(now)}</div>
        <div style={{ color: AppColors.gold, fontSize: 11, fontWeight: 600, letterSpacing: "4px", marginTop: 4 }}>
          {isEdit ? "EDIT PURCHASE" : "PURCHASES"}
        </div>
      </div>

      {/* Error */}
      {error && (
        <div style={{ background: "#FEF2F2", borderBottom: "1px solid #FECACA", padding: "10px 16px", color: AppColors.error, fontSize: 13 }}>
          ⚠️ {error}
        </div>
      )}

      {/* Success toast */}
      {saved && (
        <div style={{
          position: "fixed", top: 20, left: "50%", transform: "translateX(-50%)",
          background: AppColors.success, color: "white",
          padding: "12px 24px", borderRadius: 12,
          fontWeight: 600, zIndex: 100,
          boxShadow: "0 8px 24px rgba(16,185,129,0.4)",
          animation: "fadeSlideUp 0.3s ease",
        }}>
          ✓ Purchase {isEdit ? "updated" : "saved"} successfully!
        </div>
      )}

      {/* Table header */}
      <div style={{
        display: "flex", alignItems: "center",
        padding: "10px 16px",
        background: "#f1f5f9",
        borderBottom: "1px solid #e2e8f0",
        fontSize: 12, fontWeight: 600, color: AppColors.textSecondary,
        gap: 8,
      }}>
        <span style={{ width: 28 }}>N</span>
        <span style={{ flex: 3 }}>Article Name</span>
        <span style={{ width: 60 }}>Qty</span>
        <span style={{ width: 80 }}>Price</span>
        <span style={{ width: 80, textAlign: "right" }}>Total</span>
        <span style={{ width: 28 }} />
      </div>

      {/* Rows */}
      <div style={{ flex: 1, overflowY: "auto", padding: 12, display: "flex", flexDirection: "column", gap: 8 }}>
        {rows.map((row, i) => {
          const total = (parseFloat(row.qty) || 0) * (parseFloat(row.price) || 0);
          return (
            <div key={row.id} style={{
              display: "flex", alignItems: "center", gap: 8,
              background: "white", borderRadius: 12,
              padding: 8, border: "1px solid #f0f0f0",
            }}>
              <span style={{ width: 28, fontWeight: 600, color: AppColors.textSecondary, fontSize: 13 }}>{i + 1}</span>
              <input
                value={row.articleName}
                onChange={e => update(row.id, "articleName", e.target.value)}
                placeholder="Article..."
                style={{
                  flex: 3, padding: "8px 10px", borderRadius: 8,
                  border: "1px solid #e5e7eb", fontSize: 13, outline: "none",
                  fontFamily: "inherit",
                }}
              />
              <input
                value={row.qty}
                onChange={e => update(row.id, "qty", e.target.value.replace(/[^0-9]/g, ""))}
                placeholder="0"
                type="number" min="0"
                style={{
                  width: 60, padding: "8px 6px", borderRadius: 8,
                  border: "1px solid #e5e7eb", fontSize: 13, outline: "none",
                  fontFamily: "inherit", textAlign: "center",
                }}
              />
              <input
                value={row.price}
                onChange={e => update(row.id, "price", e.target.value.replace(/[^0-9.]/g, ""))}
                placeholder="0.00"
                type="number" min="0" step="0.01"
                style={{
                  width: 80, padding: "8px 6px", borderRadius: 8,
                  border: "1px solid #e5e7eb", fontSize: 13, outline: "none",
                  fontFamily: "inherit", textAlign: "right",
                }}
              />
              <span style={{ width: 80, textAlign: "right", fontWeight: 600, fontSize: 13, color: AppColors.accent }}>
                {formatCurrency(total)}
              </span>
              <button
                onClick={() => deleteRow(row.id)}
                style={{
                  width: 28, height: 28, borderRadius: "50%",
                  background: "#FEF2F2", border: "none",
                  color: AppColors.error, cursor: "pointer", fontSize: 14,
                  display: "flex", alignItems: "center", justifyContent: "center",
                }}
              >×</button>
            </div>
          );
        })}
      </div>

      {/* Footer */}
      <div style={{
        background: "white", padding: 20,
        boxShadow: "0 -4px 16px rgba(0,0,0,0.06)",
        borderTop: "1px solid #f0f0f0",
      }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 16 }}>
          <span style={{ fontWeight: 600, fontSize: 15 }}>Overall Total Purchase:</span>
          <span style={{ fontWeight: 700, fontSize: 20, color: AppColors.accent }}>
            {formatCurrency(overallTotal)}
          </span>
        </div>
        <div style={{ display: "flex", gap: 12 }}>
          <button
            onClick={addRow}
            style={{
              flex: 1, padding: "13px", borderRadius: 12,
              border: `1.5px solid ${AppColors.accent}`, background: "white",
              color: AppColors.accent, fontWeight: 600, cursor: "pointer",
              fontSize: 14, fontFamily: "inherit",
            }}
          >+ Add Row</button>
          <button
            onClick={save}
            disabled={saving}
            style={{
              flex: 2, padding: "13px", borderRadius: 12,
              background: saving ? "#9ca3af" : AppColors.primary,
              border: "none", color: "white",
              fontWeight: 600, cursor: saving ? "default" : "pointer",
              fontSize: 14, fontFamily: "inherit",
              transition: "background 0.2s",
            }}
          >
            {saving ? "Saving..." : isEdit ? "Update Purchase" : "Save Purchase"}
          </button>
        </div>
      </div>
    </div>
  );
}

// ─── View Purchases ───────────────────────────────────────────────────────────
function ViewPurchases({ purchases, onBack, onEdit, onDelete, onDeleteItem }) {
  const [selectedDate, setSelectedDate] = useState(
    new Date().toISOString().split("T")[0]
  );
  const [expanded, setExpanded] = useState(null);

  const filtered = purchases.filter(p => {
    const pd = new Date(p.date).toISOString().split("T")[0];
    return pd === selectedDate;
  });

  return (
    <div style={{ display: "flex", flexDirection: "column", height: "100vh", background: "#f8f9fa" }}>
      {/* Header */}
      <div style={{ background: AppColors.primary, padding: "16px 20px 20px", color: "white" }}>
        <div style={{ display: "flex", alignItems: "center", gap: 12, marginBottom: 16 }}>
          <button onClick={onBack} style={{ background: "none", border: "none", color: "white", cursor: "pointer", fontSize: 22, padding: 0 }}>‹</button>
          <span style={{ fontWeight: 600, fontSize: 17, flex: 1 }}>View Purchases</span>
          <input
            type="date"
            value={selectedDate}
            onChange={e => setSelectedDate(e.target.value)}
            style={{
              background: "rgba(255,255,255,0.15)", border: "1px solid rgba(255,255,255,0.2)",
              color: "white", borderRadius: 8, padding: "6px 10px", fontSize: 13,
              cursor: "pointer", outline: "none", colorScheme: "dark",
            }}
          />
        </div>
        <div style={{ fontWeight: 600, fontSize: 15 }}>{formatDate(new Date(selectedDate + "T12:00:00"))}</div>
      </div>

      <div style={{ flex: 1, overflowY: "auto", padding: 16 }}>
        {filtered.length === 0 ? (
          <div style={{ textAlign: "center", padding: "60px 0", color: AppColors.textSecondary }}>
            <div style={{ fontSize: 48, marginBottom: 16 }}>📭</div>
            No purchases for this date.
          </div>
        ) : (
          <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            {filtered.map((p, i) => (
              <div key={p.id} style={{
                background: "white", borderRadius: 16,
                boxShadow: "0 4px 12px rgba(0,0,0,0.04)",
                overflow: "hidden",
              }}>
                {/* Purchase header */}
                <div style={{ display: "flex", alignItems: "center", padding: "14px 16px", gap: 12 }}>
                  <div style={{
                    width: 36, height: 36, borderRadius: 10,
                    background: "rgba(15,52,96,0.08)",
                    display: "flex", alignItems: "center", justifyContent: "center",
                    fontWeight: 700, color: AppColors.accent, fontSize: 14,
                  }}>{i + 1}</div>
                  <div style={{ flex: 1 }}>
                    <div style={{ fontWeight: 600, fontSize: 13, color: AppColors.textSecondary }}>
                      {new Date(p.date).toLocaleTimeString()}
                    </div>
                    <div style={{ fontWeight: 700, fontSize: 16, color: AppColors.accent }}>
                      {formatCurrency(p.overallTotal)}
                    </div>
                  </div>
                  <button
                    onClick={() => setExpanded(expanded === p.id ? null : p.id)}
                    style={{ background: "none", border: "none", cursor: "pointer", fontSize: 20, color: AppColors.textSecondary }}
                  >{expanded === p.id ? "▲" : "▼"}</button>
                  <button
                    onClick={() => onEdit(p)}
                    style={{ background: "rgba(15,52,96,0.08)", border: "none", cursor: "pointer", borderRadius: 8, padding: "6px 10px", color: AppColors.accent, fontSize: 12, fontWeight: 600, fontFamily: "inherit" }}
                  >Edit</button>
                  <button
                    onClick={() => onDelete(p.id)}
                    style={{ background: "#FEF2F2", border: "none", cursor: "pointer", borderRadius: 8, padding: "6px 10px", color: AppColors.error, fontSize: 12, fontWeight: 600, fontFamily: "inherit" }}
                  >Delete</button>
                </div>

                {/* Items */}
                {expanded === p.id && (
                  <div style={{ borderTop: "1px solid #f0f0f0" }}>
                    {/* Column headers */}
                    <div style={{ display: "flex", padding: "8px 16px", background: "#f8f9fa", fontSize: 11, fontWeight: 600, color: AppColors.textSecondary, gap: 8 }}>
                      <span style={{ width: 24 }}>N</span>
                      <span style={{ flex: 1 }}>Article</span>
                      <span style={{ width: 40 }}>Qty</span>
                      <span style={{ width: 70, textAlign: "right" }}>Price</span>
                      <span style={{ width: 75, textAlign: "right" }}>Total</span>
                      <span style={{ width: 50 }} />
                    </div>
                    {p.items.map((item, j) => (
                      <div key={item.id} style={{ display: "flex", alignItems: "center", padding: "10px 16px", borderTop: "1px solid #f5f5f5", gap: 8 }}>
                        <span style={{ width: 24, color: AppColors.textSecondary, fontSize: 12 }}>{j + 1}</span>
                        <span style={{ flex: 1, fontSize: 13 }}>{item.articleName}</span>
                        <span style={{ width: 40, fontSize: 13, color: AppColors.textSecondary }}>×{item.quantity}</span>
                        <span style={{ width: 70, textAlign: "right", fontSize: 13 }}>{formatCurrency(item.purchasePrice)}</span>
                        <span style={{ width: 75, textAlign: "right", fontWeight: 600, color: AppColors.accent, fontSize: 13 }}>{formatCurrency(item.totalPrice)}</span>
                        <button
                          onClick={() => onDeleteItem(p.id, item.id)}
                          style={{ width: 50, padding: "4px", background: "none", border: "none", cursor: "pointer", color: AppColors.error, fontSize: 11, fontFamily: "inherit", fontWeight: 600 }}
                        >Remove</button>
                      </div>
                    ))}
                    <div style={{ display: "flex", justifyContent: "space-between", padding: "12px 16px", background: "#f8faff", borderTop: "1px solid #e2e8f0" }}>
                      <span style={{ fontWeight: 700, color: AppColors.textSecondary, fontSize: 13 }}>Total:</span>
                      <span style={{ fontWeight: 700, color: AppColors.accent, fontSize: 16 }}>{formatCurrency(p.overallTotal)}</span>
                    </div>
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

// ─── Log Track ────────────────────────────────────────────────────────────────
function LogTrack({ logs, onBack, onClear }) {
  const [showConfirm, setShowConfirm] = useState(false);

  const iconFor = (log) => {
    if (log.type === "auth") return "👆";
    if (log.type === "system") return "⚙️";
    if (log.action.includes("created")) return "✅";
    if (log.action.includes("deleted")) return "🗑️";
    if (log.action.includes("updated")) return "✏️";
    return "📋";
  };

  return (
    <div style={{ display: "flex", flexDirection: "column", height: "100vh", background: "#f8f9fa" }}>
      <div style={{ background: AppColors.primary, padding: "16px 20px 20px", color: "white" }}>
        <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
          <button onClick={onBack} style={{ background: "none", border: "none", color: "white", cursor: "pointer", fontSize: 22, padding: 0 }}>‹</button>
          <span style={{ fontWeight: 600, fontSize: 17, flex: 1 }}>Log Track</span>
          <button
            onClick={() => setShowConfirm(true)}
            style={{ background: "rgba(239,68,68,0.15)", border: "1px solid rgba(239,68,68,0.3)", borderRadius: 8, padding: "6px 12px", color: "#fca5a5", cursor: "pointer", fontSize: 13, fontFamily: "inherit" }}
          >Clear Logs</button>
        </div>
      </div>

      {showConfirm && (
        <div style={{ position: "fixed", inset: 0, background: "rgba(0,0,0,0.5)", display: "flex", alignItems: "center", justifyContent: "center", zIndex: 100 }}>
          <div style={{ background: "white", borderRadius: 16, padding: 24, maxWidth: 320, width: "90%", boxShadow: "0 20px 60px rgba(0,0,0,0.3)" }}>
            <div style={{ fontWeight: 700, fontSize: 18, marginBottom: 8 }}>Clear All Logs</div>
            <div style={{ color: AppColors.textSecondary, fontSize: 14, marginBottom: 24 }}>
              This will permanently delete all log entries. Continue?
            </div>
            <div style={{ display: "flex", gap: 12 }}>
              <button onClick={() => setShowConfirm(false)} style={{ flex: 1, padding: "10px", borderRadius: 10, border: "1px solid #e5e7eb", background: "white", cursor: "pointer", fontFamily: "inherit", fontWeight: 600 }}>Cancel</button>
              <button onClick={() => { onClear(); setShowConfirm(false); }} style={{ flex: 1, padding: "10px", borderRadius: 10, border: "none", background: AppColors.error, color: "white", cursor: "pointer", fontFamily: "inherit", fontWeight: 600 }}>Clear</button>
            </div>
          </div>
        </div>
      )}

      <div style={{ flex: 1, overflowY: "auto", padding: 16 }}>
        {logs.length === 0 ? (
          <div style={{ textAlign: "center", padding: "60px 0", color: AppColors.textSecondary }}>
            <div style={{ fontSize: 48, marginBottom: 16 }}>📭</div>
            No activity yet.
          </div>
        ) : (
          <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
            {[...logs].reverse().map(log => (
              <div key={log.id} style={{
                display: "flex", alignItems: "flex-start", gap: 12,
                background: "white", borderRadius: 12,
                padding: "12px 14px",
                border: "1px solid #f0f0f0",
              }}>
                <div style={{
                  width: 36, height: 36, borderRadius: 10,
                  background: log.type === "auth" ? "rgba(15,52,96,0.08)" : log.type === "system" ? "rgba(245,158,11,0.1)" : "rgba(16,185,129,0.1)",
                  display: "flex", alignItems: "center", justifyContent: "center",
                  fontSize: 18, flexShrink: 0,
                }}>{iconFor(log)}</div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontWeight: 500, fontSize: 13, marginBottom: 2 }}>{log.action}</div>
                  <div style={{ color: AppColors.textSecondary, fontSize: 11 }}>{formatTimestamp(log.timestamp)}</div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

// ─── Main App ─────────────────────────────────────────────────────────────────
export default function App() {
  const [screen, setScreen] = useState("auth");
  const [purchases, setPurchases] = useState([
    {
      id: uid(),
      date: new Date(),
      overallTotal: 245.50,
      items: [
        { id: uid(), articleName: "Laptop Bag", quantity: 1, purchasePrice: 120, totalPrice: 120 },
        { id: uid(), articleName: "USB Hub", quantity: 2, purchasePrice: 37.75, totalPrice: 75.50 },
        { id: uid(), articleName: "Phone Case", quantity: 1, purchasePrice: 50, totalPrice: 50 },
      ]
    }
  ]);
  const [logs, setLogs] = useState([
    { id: uid(), action: "Auth success", type: "auth", timestamp: new Date() },
    { id: uid(), action: "Purchase created with 3 items", type: "purchase", timestamp: new Date(Date.now() - 60000) },
  ]);
  const [editingPurchase, setEditingPurchase] = useState(null);

  const addLog = (action, type = "purchase") =>
    setLogs(prev => [...prev, { id: uid(), action, type, timestamp: new Date() }]);

  const handleSavePurchase = (purchase, mode) => {
    if (mode === "update") {
      setPurchases(prev => prev.map(p => p.id === purchase.id ? purchase : p));
      addLog(`Purchase #${purchase.id} updated`);
    } else {
      setPurchases(prev => [...prev, purchase]);
      addLog(`Purchase created with ${purchase.items.length} items`);
    }
    setEditingPurchase(null);
    setScreen("dashboard");
  };

  const handleDeletePurchase = (id) => {
    setPurchases(prev => prev.filter(p => p.id !== id));
    addLog(`Purchase #${id} deleted`);
  };

  const handleDeleteItem = (purchaseId, itemId) => {
    setPurchases(prev => prev.map(p => {
      if (p.id !== purchaseId) return p;
      const items = p.items.filter(i => i.id !== itemId);
      const overallTotal = items.reduce((s, i) => s + i.totalPrice, 0);
      return { ...p, items, overallTotal };
    }));
    addLog(`Item removed from purchase #${purchaseId}`);
  };

  const handleClearLogs = () => {
    setLogs([]);
    setTimeout(() => addLog("Logs Cleared", "system"), 50);
  };

  return (
    <div style={{ maxWidth: 420, margin: "0 auto", minHeight: "100vh", background: "white", position: "relative", fontFamily: "'Segoe UI', system-ui, sans-serif", overflow: "hidden" }}>
      <style>{`
        * { box-sizing: border-box; }
        input { font-family: inherit; }
        button { font-family: inherit; }
        @keyframes fadeSlideUp {
          from { opacity: 0; transform: translateY(20px); }
          to { opacity: 1; transform: translateY(0); }
        }
        @keyframes spin {
          to { transform: rotate(360deg); }
        }
        @keyframes pulse {
          0%, 100% { transform: scale(1); }
          50% { transform: scale(1.08); }
        }
      `}</style>

      {screen === "auth" && (
        <AuthScreen onSuccess={(authLogs) => {
          setLogs(prev => [...prev, ...authLogs]);
          setScreen("dashboard");
        }} />
      )}

      {screen === "dashboard" && (
        <Dashboard onNavigate={(key) => {
          if (key === "create") { setEditingPurchase(null); setScreen("create"); }
          else if (key === "view") setScreen("view");
          else if (key === "logs") setScreen("logs");
        }} />
      )}

      {screen === "create" && (
        <CreatePurchase
          onBack={() => setScreen("dashboard")}
          onSave={handleSavePurchase}
          initialPurchase={editingPurchase}
        />
      )}

      {screen === "view" && (
        <ViewPurchases
          purchases={purchases}
          onBack={() => setScreen("dashboard")}
          onEdit={(p) => { setEditingPurchase(p); setScreen("create"); }}
          onDelete={handleDeletePurchase}
          onDeleteItem={handleDeleteItem}
        />
      )}

      {screen === "logs" && (
        <LogTrack
          logs={logs}
          onBack={() => setScreen("dashboard")}
          onClear={handleClearLogs}
        />
      )}
    </div>
  );
}
