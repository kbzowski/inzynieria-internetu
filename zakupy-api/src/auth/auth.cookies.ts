import type { Response } from 'express';
import { env } from '../env.js';

export const ACCESS_COOKIE = 'access_token';

// token tylko w ciasteczku httpOnly: JavaScript strony go nie odczyta,
// a przegladarka sama dolaczy go do zapytan
export function setAuthCookies(response: Response, accessToken: string) {
  response.cookie(ACCESS_COOKIE, accessToken, {
    httpOnly: true,
    // nie z zapytan wyslanych z innej witryny (opis w README, krok 11)
    sameSite: 'strict',
    // w Expressie maxAge podaje sie w milisekundach
    maxAge: env.ACCESS_TOKEN_TTL * 1000,
  });
}

export function clearAuthCookies(response: Response) {
  response.clearCookie(ACCESS_COOKIE);
}
