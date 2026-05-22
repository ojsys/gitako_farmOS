import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';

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

describe('App', () => {
  it('renders the operating overview at /', () => {
    renderWithProviders('/');
    expect(screen.getByRole('heading', { name: /operating overview/i })).toBeInTheDocument();
  });

  it('renders the login page at /login', () => {
    renderWithProviders('/login');
    expect(screen.getByRole('heading', { name: /sign in/i })).toBeInTheDocument();
  });
});
