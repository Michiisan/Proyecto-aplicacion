/**
 * Mock Auth Service - Simula Supabase Auth
 * Solo para desarrollo local sin backend
 * Activar con: VITE_MOCK_AUTH=true en .env.local
 */

import type { User, Session } from '@supabase/supabase-js';
import type { SignUpInput, SignInInput } from '@/types/user';
import { v4 as uuidv4 } from 'uuid';

// ============================================
// STORAGE KEYS
// ============================================

const STORAGE_KEY = 'mock_auth';
const USERS_KEY = 'mock_auth_users';

// ============================================
// TIPOS MOCK
// ============================================

interface MockUser {
  id: string;
  email: string;
  passwordHash: string; // Salted SHA-256 hash
  passwordSalt: string; // Salt usado para el hash
  role: 'client' | 'merchant';
  business_name?: string;
  created_at: string;
  email_confirmed_at: string;
  user_metadata: {
    role: 'client' | 'merchant';
    business_name?: string;
  };
}

interface MockSession {
  access_token: string;
  refresh_token: string;
  expires_at: number;
  expires_in: number;
  token_type: 'bearer';
  user: MockUser;
}

// ============================================
// HELPERS
// ============================================

function getStoredUsers(): MockUser[] {
  if (typeof window === 'undefined') return [];
  try {
    const stored = localStorage.getItem(USERS_KEY);
    return stored ? JSON.parse(stored) : [];
  } catch {
    return [];
  }
}

function saveUsers(users: MockUser[]): void {
  if (typeof window !== 'undefined') {
    localStorage.setItem(USERS_KEY, JSON.stringify(users));
  }
}

function getStoredSession(): MockSession | null {
  if (typeof window === 'undefined') return null;
  try {
    const stored = localStorage.getItem(STORAGE_KEY);
    return stored ? JSON.parse(stored) : null;
  } catch {
    return null;
  }
}

function saveSession(session: MockSession | null): void {
  if (typeof window !== 'undefined') {
    if (session) {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(session));
    } else {
      localStorage.removeItem(STORAGE_KEY);
    }
  }
}

function simulateLatency(ms: number = 300): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}

// Hash con salt usando Web Crypto API (SHA-256)
// Salt se almacena como hex string (32 chars = 16 bytes)
async function hashPassword(
  password: string,
  salt?: string
): Promise<{ hash: string; salt: string }> {
  const encoder = new TextEncoder();
  // Decodificar salt hex a bytes si se proporciona, sino generar nuevos 16 bytes aleatorios
  const saltBytes = salt
    ? new Uint8Array(salt.match(/.{1,2}/g)!.map(byte => parseInt(byte, 16)))
    : crypto.getRandomValues(new Uint8Array(16));
  const saltStr = Array.from(saltBytes)
    .map(b => b.toString(16).padStart(2, '0'))
    .join('');
  // Hash de password + salt bytes (no password + saltStr)
  const passwordBytes = encoder.encode(password);
  const combined = new Uint8Array(passwordBytes.length + saltBytes.length);
  combined.set(passwordBytes);
  combined.set(saltBytes, passwordBytes.length);
  const hashBuffer = await crypto.subtle.digest('SHA-256', combined);
  const hash = Array.from(new Uint8Array(hashBuffer))
    .map(b => b.toString(16).padStart(2, '0'))
    .join('');
  return { hash, salt: saltStr };
}

// Verifica contraseña contra hash almacenado
async function verifyPassword(password: string, hash: string, salt: string): Promise<boolean> {
  const { hash: computedHash } = await hashPassword(password, salt);
  return computedHash === hash;
}

// Genera tokens criptográficamente seguros
function generateTokens(_user: MockUser): { access_token: string; refresh_token: string } {
  const accessTokenBytes = crypto.getRandomValues(new Uint8Array(32));
  const access_token =
    'mock_access_' +
    Array.from(accessTokenBytes)
      .map(b => b.toString(16).padStart(2, '0'))
      .join('');
  const refresh_token = `mock_refresh_${uuidv4()}`;
  return { access_token, refresh_token };
}

function mapToSupabaseUser(user: MockUser): User {
  return {
    id: user.id,
    aud: 'authenticated',
    role: 'authenticated',
    email: user.email,
    email_confirmed_at: user.email_confirmed_at,
    phone: '',
    confirmed_at: user.email_confirmed_at,
    last_sign_in_at: user.created_at,
    app_metadata: { provider: 'email', providers: ['email'] },
    user_metadata: user.user_metadata,
    identities: [
      {
        identity_id: user.id,
        id: user.id,
        user_id: user.id,
        identity_data: { email: user.email },
        provider: 'email',
        last_sign_in_at: user.created_at,
        created_at: user.created_at,
        updated_at: user.created_at,
      },
    ],
    created_at: user.created_at,
    updated_at: user.created_at,
    is_anonymous: false,
  } as User;
}

function mapToSupabaseSession(session: MockSession): Session {
  return {
    access_token: session.access_token,
    refresh_token: session.refresh_token,
    expires_at: session.expires_at,
    expires_in: session.expires_in,
    token_type: session.token_type,
    user: mapToSupabaseUser(session.user),
  } as Session;
}

// ============================================
// MOCK AUTH API
// ============================================

export const mockAuthApi = {
  async signUp(input: SignUpInput): Promise<{ user: User | null; session: Session | null }> {
    await simulateLatency(400);

    const users = getStoredUsers();

    // Verificar si email ya existe
    if (users.some(u => u.email.toLowerCase() === input.email.toLowerCase())) {
      throw new Error('Este email ya está registrado');
    }

    // SINGLE ADMIN RESTRICTION: Solo permitir UN usuario merchant/admin
    if (input.role === 'merchant') {
      const existingMerchant = users.find(u => u.role === 'merchant');
      if (existingMerchant) {
        throw new Error('Ya existe una cuenta de administrador. No se pueden crear más.');
      }
    }

    const { hash: passwordHash, salt: passwordSalt } = await hashPassword(input.password);
    const now = new Date().toISOString();
    const newUser: MockUser = {
      id: uuidv4(),
      email: input.email,
      passwordHash,
      passwordSalt,
      role: input.role || 'client',
      business_name: input.role === 'merchant' ? input.business_name : undefined,
      created_at: now,
      email_confirmed_at: now,
      user_metadata: {
        role: input.role || 'client',
        business_name: input.role === 'merchant' ? input.business_name : undefined,
      },
    };

    users.push(newUser);
    saveUsers(users);

    const tokens = generateTokens(newUser);
    const session: MockSession = {
      ...tokens,
      expires_at: Math.floor(Date.now() / 1000) + 3600, // 1 hora
      expires_in: 3600,
      token_type: 'bearer',
      user: newUser,
    };

    saveSession(session);

    return {
      user: mapToSupabaseUser(newUser),
      session: mapToSupabaseSession(session),
    };
  },

  async signIn(input: SignInInput): Promise<{ user: User | null; session: Session | null }> {
    await simulateLatency(300);

    const users = getStoredUsers();
    const user = users.find(u => u.email.toLowerCase() === input.email.toLowerCase());

    if (!user) {
      throw new Error('Email o contraseña incorrectos');
    }

    // Verificar contraseña con hash
    const isValid = await verifyPassword(input.password, user.passwordHash, user.passwordSalt);
    if (!isValid) {
      throw new Error('Email o contraseña incorrectos');
    }

    const tokens = generateTokens(user);
    const session: MockSession = {
      ...tokens,
      expires_at: Math.floor(Date.now() / 1000) + 3600,
      expires_in: 3600,
      token_type: 'bearer',
      user,
    };

    saveSession(session);

    return {
      user: mapToSupabaseUser(user),
      session: mapToSupabaseSession(session),
    };
  },

  async signOut(): Promise<void> {
    await simulateLatency(100);
    saveSession(null);
  },

  async getSession(): Promise<Session | null> {
    await simulateLatency(100);
    const session = getStoredSession();
    if (!session) return null;

    // Verificar expiración
    if (session.expires_at * 1000 < Date.now()) {
      saveSession(null);
      return null;
    }

    return mapToSupabaseSession(session);
  },

  async getUser(): Promise<User | null> {
    const session = await mockAuthApi.getSession();
    return session?.user ?? null;
  },

  // Obtener usuario actual (para crear órdenes)
  _getCurrentUser(): User | null {
    if (typeof window === 'undefined') return null;
    const session = getStoredSession();
    return session ? mapToSupabaseUser(session.user) : null;
  },

  // Verificar si ya existe un merchant (para UI - boolean only, no expone datos sensibles)
  _hasMerchant(): boolean {
    if (typeof window === 'undefined') return false;
    const users = getStoredUsers();
    return users.some(u => u.role === 'merchant');
  },

  // Para testing/debug
  _reset(): void {
    if (typeof window !== 'undefined') {
      localStorage.removeItem(STORAGE_KEY);
      localStorage.removeItem(USERS_KEY);
    }
  },

  async _createDemoUsers(): Promise<void> {
    // Only create demo users if no users exist yet
    const existingUsers = getStoredUsers();
    if (existingUsers.length > 0) {
      return; // Don't overwrite existing registered users
    }

    const now = '2026-12-01T10:00:00Z';

    // Compute hashes for real credentials
    const adminSalt = '00000000000000000000000000000001';
    const clientSalt = '00000000000000000000000000000002';
    const adminPassword = 'AdminPass123!';
    const clientPassword = 'ClientePass123!';

    const { hash: adminHash } = await hashPassword(adminPassword, adminSalt);
    const { hash: clientHash } = await hashPassword(clientPassword, clientSalt);

    const users: MockUser[] = [
      // Admin user (single merchant)
      {
        id: 'admin-1797108606230',
        email: 'admin1797108606230@example.com',
        passwordHash: adminHash,
        passwordSalt: adminSalt,
        role: 'merchant',
        business_name: 'Mi Tienda Admin',
        created_at: now,
        email_confirmed_at: now,
        user_metadata: { role: 'merchant', business_name: 'Mi Tienda Admin' },
      },
      // Client user
      {
        id: 'client-1797109676432',
        email: 'cliente1797109676432@example.com',
        passwordHash: clientHash,
        passwordSalt: clientSalt,
        role: 'client',
        created_at: now,
        email_confirmed_at: now,
        user_metadata: { role: 'client' },
      },
    ];
    saveUsers(users);
  },
};

// ============================================
// CONSTANTES COMPARTIDAS
// ============================================

// ID fijo para el merchant/admin demo - debe coincidir en mockAuth, mockProducts, mockOrders
export const DEMO_MERCHANT_ID = 'admin-1797108606230';
export const DEMO_CLIENT_ID = 'client-1797109676432';

// ============================================
// DETECTOR DE MODO MOCK
// ============================================
// SECURITY NOTE: This intentionally does NOT check import.meta.env.DEV
// This is a MOCK-FIRST PORTFOLIO PROJECT - mock mode IS production mode.
// There is no real backend (Supabase/Stripe). The app runs entirely on localStorage.
// Deploy target: Vercel with VITE_MOCK_*=true env vars.
// Adding && import.meta.env.DEV would BREAK the live portfolio deployment.
// See: project-decisions.md "Mock-first offline e-commerce"
export function isMockAuthEnabled(): boolean {
  return import.meta.env.VITE_MOCK_AUTH === 'true';
}
