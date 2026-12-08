import type { Response } from 'express';
import { env } from '../env.js';
import type { Session } from './auth.service.js';

export const ACCESS_COOKIE = 'access_token';
export const REFRESH_COOKIE = 'refresh_token';

// tokeny tylko w ciasteczkach httpOnly: JavaScript strony ich nie odczyta,
// a przegladarka sama dolaczy je do zapytan
export function setAuthCookies(response: Response, session: Session) {
  response.cookie(ACCESS_COOKIE, session.accessToken, {
    httpOnly: true,
    // oba ciasteczka nie z zapytan wyslanych z innej witryny (opis w README, krok 11)
    sameSite: 'strict',
    // w Expressie maxAge podaje sie w milisekundach
    maxAge: env.ACCESS_TOKEN_TTL * 1000,
  });
  response.cookie(REFRESH_COOKIE, session.refreshToken, {
    httpOnly: true,
    sameSite: 'strict',
    // refresh token potrzebny jest tylko trasom /auth/...
    path: '/auth',
    maxAge: env.REFRESH_TOKEN_TTL * 1000,
  });
}

// path musi byc taki sam jak przy ustawianiu, inaczej przegladarka nie usunie ciasteczka
export function clearAuthCookies(response: Response) {
  response.clearCookie(ACCESS_COOKIE);
  response.clearCookie(REFRESH_COOKIE, { path: '/auth' });
}
