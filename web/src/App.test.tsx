import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { afterEach, describe, expect, it } from 'vitest';

import { App } from './App';

function renderWithProviders(initial: string) {
  const client = new QueryClient();
  return render(
    <QueryClientProvider client={client}>
      <MemoryRouter initialEntries={[initial]}>
        <App />
      </MemoryRouter>
    </QueryClientProvider>,
  );
}

afterEach(() => {
  localStorage.clear();
});

describe('App', () => {
  it('renders the login page at /login', () => {
    renderWithProviders('/login');
    expect(screen.getByRole('heading', { name: /sign in/i })).toBeInTheDocument();
  });

  it('redirects unauthenticated users from the dashboard to login', () => {
    renderWithProviders('/');
    // RequireAuth bounces to /login when there is no access token.
    expect(screen.getByRole('heading', { name: /sign in/i })).toBeInTheDocument();
  });
});
