// Pure helpers for the "401 → sign-in page" redirect. No Nuxt imports, so they can be unit tested in node.

export const UNAUTHORIZED_MESSAGE = 'Please sign in to continue';

const SIGN_IN_PATHS: Record<string, string> = {
  vendors: '/vendors/sign-in',
  customers: '/customers/sign-in',
};

// The sign-in page for the area of the app the user is in, or null outside /vendors and /customers.
export const signInPathFor = (path: string): string | null => {
  const area = path.split('/')[1] ?? '';
  return SIGN_IN_PATHS[area] ?? null;
};

// Only allow redirects back to a path inside this app (blocks "//evil.com" and "https://..." open redirects).
export const safeRedirectPath = (value: unknown, fallback: string): string => {
  if (typeof value !== 'string') return fallback;
  if (!value.startsWith('/') || value.startsWith('//') || value.startsWith('/\\')) return fallback;
  return value;
};
