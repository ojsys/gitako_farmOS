import { useState } from 'react';

import { useAnomalies, useCopilotChat } from '../../api/hooks';
import { Card, CardHeader } from '../../components/Card';
import { PageHeader } from '../../components/PageHeader';
import { StatusBadge, type BadgeTone } from '../../components/StatusBadge';

interface ChatMessage {
  role: 'user' | 'assistant';
  text: string;
}

const SEVERITY_TONE: Record<string, BadgeTone> = { high: 'danger', medium: 'warning', low: 'info' };

const SUGGESTIONS = [
  'How is my cash position?',
  'Which tasks are due this week?',
  'How is my flock performing?',
  'Am I running low on any stock?',
];

export function CopilotPage() {
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [input, setInput] = useState('');
  const chat = useCopilotChat();
  const anomalies = useAnomalies();

  function send(text: string) {
    const message = text.trim();
    if (!message || chat.isPending) return;
    setMessages((m) => [...m, { role: 'user', text: message }]);
    setInput('');
    chat.mutate(message, {
      onSuccess: (data) => setMessages((m) => [...m, { role: 'assistant', text: data.reply }]),
      onError: () =>
        setMessages((m) => [...m, { role: 'assistant', text: 'Sorry — I couldn’t answer that just now.' }]),
    });
  }

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader eyebrow="Beta" title="Co-Pilot" />

      <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 'var(--space-lg)' }}>
        <Card padding="lg" style={{ display: 'flex', flexDirection: 'column', height: '70vh' }}>
          <div style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 'var(--space-md)' }}>
            {messages.length === 0 && (
              <div style={{ color: 'var(--color-text-secondary)', fontSize: 13 }}>
                Ask about your farm’s money, performance, tasks, or stock.
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginTop: 'var(--space-md)' }}>
                  {SUGGESTIONS.map((s) => (
                    <button
                      key={s}
                      onClick={() => send(s)}
                      style={{
                        padding: '6px 12px',
                        borderRadius: 999,
                        border: '1px solid var(--color-border)',
                        background: 'var(--color-surface-muted)',
                        cursor: 'pointer',
                        fontSize: 12,
                      }}
                    >
                      {s}
                    </button>
                  ))}
                </div>
              </div>
            )}
            {messages.map((m, i) => (
              <div
                key={i}
                style={{
                  alignSelf: m.role === 'user' ? 'flex-end' : 'flex-start',
                  maxWidth: '80%',
                  background: m.role === 'user' ? 'var(--color-brand-soft)' : 'var(--color-surface-muted)',
                  borderRadius: 'var(--radius-md)',
                  padding: 'var(--space-md)',
                  fontSize: 13,
                  whiteSpace: 'pre-wrap',
                }}
              >
                {m.text}
              </div>
            ))}
            {chat.isPending && (
              <div style={{ color: 'var(--color-text-secondary)', fontSize: 13 }}>Thinking…</div>
            )}
          </div>

          <form
            onSubmit={(e) => {
              e.preventDefault();
              send(input);
            }}
            style={{ display: 'flex', gap: 'var(--space-sm)', marginTop: 'var(--space-md)' }}
          >
            <input
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder="Ask Gitako…"
              style={{
                flex: 1,
                padding: '10px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 14,
              }}
            />
            <button
              type="submit"
              disabled={chat.isPending || !input.trim()}
              style={{
                padding: '10px 18px',
                borderRadius: 'var(--radius-md)',
                border: 'none',
                background: 'var(--color-brand)',
                color: '#fff',
                fontWeight: 600,
                cursor: 'pointer',
              }}
            >
              Send
            </button>
          </form>
        </Card>

        <Card padding="lg">
          <CardHeader title="Anomalies" subtitle="Things worth a look" />
          {(anomalies.data ?? []).length === 0 ? (
            <div style={{ color: 'var(--color-text-secondary)', fontSize: 13 }}>Nothing unusual right now.</div>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-md)' }}>
              {(anomalies.data ?? []).map((a, i) => (
                <div key={i} style={{ display: 'flex', gap: 8, alignItems: 'flex-start' }}>
                  <StatusBadge label={a.severity} tone={SEVERITY_TONE[a.severity] ?? 'neutral'} />
                  <div style={{ fontSize: 13 }}>{a.message}</div>
                </div>
              ))}
            </div>
          )}
        </Card>
      </div>
    </div>
  );
}
