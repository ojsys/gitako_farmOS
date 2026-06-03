import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

import { api } from '../../api/client';

/**
 * Email-OTP login. Two-step: request → verify.
 * Backend endpoints: /api/auth/otp/request, /api/auth/otp/verify.
 */
export function LoginPage() {
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [step, setStep] = useState<'email' | 'code'>('email');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const navigate = useNavigate();

  async function requestCode(e: React.FormEvent) {
    e.preventDefault();
    setError('');
    setBusy(true);
    try {
      await api.post('/api/auth/otp/request', { email, phone: '' });
      setStep('code');
    } catch (err) {
      setError(extractError(err));
    } finally {
      setBusy(false);
    }
  }

  async function verifyCode(e: React.FormEvent) {
    e.preventDefault();
    setError('');
    setBusy(true);
    try {
      const { data } = await api.post('/api/auth/otp/verify', { email, phone: '', code });
      localStorage.setItem('access_token', data.access);
      localStorage.setItem('refresh_token', data.refresh);
      navigate('/', { replace: true });
    } catch (err) {
      setError(extractError(err));
    } finally {
      setBusy(false);
    }
  }

  return (
    <div
      style={{
        minHeight: '100vh',
        display: 'grid',
        placeItems: 'center',
        background: 'var(--color-bg)',
      }}
    >
      <form
        onSubmit={step === 'email' ? requestCode : verifyCode}
        style={{
          background: 'var(--color-surface)',
          padding: 'var(--space-xxl)',
          borderRadius: 'var(--radius-lg)',
          border: '1px solid var(--color-border)',
          width: 380,
          display: 'flex',
          flexDirection: 'column',
          gap: 'var(--space-lg)',
        }}
      >
        <div>
          <div style={{ color: 'var(--color-brand)', fontWeight: 700, fontSize: 22 }}>Gitako</div>
          <h1 style={{ margin: '8px 0 0', fontSize: 22, fontWeight: 600 }}>
            {step === 'email' ? 'Sign in to your farm' : 'Enter the code we sent'}
          </h1>
          <p style={{ color: 'var(--color-text-secondary)', margin: '4px 0 0' }}>
            {step === 'email'
              ? "We'll send you a 6-digit code."
              : `Sent to ${email}.`}
          </p>
        </div>

        {step === 'email' ? (
          <Field
            label="Email address"
            value={email}
            onChange={setEmail}
            placeholder="farmer@example.com"
            type="email"
            autoFocus
          />
        ) : (
          <Field
            label="6-digit code"
            value={code}
            onChange={setCode}
            placeholder="123456"
            type="text"
            autoFocus
          />
        )}

        {error && <div style={{ color: 'var(--color-danger)', fontSize: 13 }}>{error}</div>}

        <button
          type="submit"
          disabled={busy}
          style={{
            background: 'var(--color-brand-deep)',
            color: 'white',
            padding: '14px 20px',
            borderRadius: 'var(--radius-xl)',
            border: 'none',
            fontWeight: 600,
            cursor: busy ? 'wait' : 'pointer',
          }}
        >
          {step === 'email' ? 'Send code' : 'Continue'}
        </button>

        {step === 'code' && (
          <button
            type="button"
            onClick={() => setStep('email')}
            style={{ background: 'none', border: 'none', color: 'var(--color-text-secondary)', cursor: 'pointer' }}
          >
            Use a different email
          </button>
        )}
      </form>
    </div>
  );
}

function Field({
  label, value, onChange, placeholder, type = 'text', autoFocus,
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  placeholder?: string;
  type?: string;
  autoFocus?: boolean;
}) {
  return (
    <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
      <span style={{ fontSize: 13, color: 'var(--color-text-secondary)' }}>{label}</span>
      <input
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        type={type}
        autoFocus={autoFocus}
        style={{
          padding: '12px 14px',
          borderRadius: 'var(--radius-md)',
          border: '1px solid var(--color-border)',
          fontSize: 15,
          fontFamily: 'inherit',
        }}
      />
    </label>
  );
}

function extractError(err: unknown): string {
  if (err && typeof err === 'object' && 'response' in err) {
    const r = (err as { response?: { data?: { detail?: string } } }).response;
    if (r?.data?.detail) return r.data.detail;
  }
  return 'Something went wrong. Try again.';
}
