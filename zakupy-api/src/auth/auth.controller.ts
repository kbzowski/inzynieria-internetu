import {
  Body,
  Controller,
  Cookies,
  Get,
  HttpCode,
  Post,
  Req,
  Res,
  UseGuards,
} from '@nestjs/common';
import { ApiCookieAuth } from '@nestjs/swagger';
import type { Response } from 'express';
import {
  clearAuthCookies,
  REFRESH_COOKIE,
  setAuthCookies,
} from './auth.cookies.js';
import { credentialsSchema, type CredentialsDto } from './auth.dto.js';
import { AuthGuard, type AuthRequest } from './auth.guard.js';
import { AuthService } from './auth.service.js';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('register')
  register(@Body({ schema: credentialsSchema }) data: CredentialsDto) {
    return this.authService.register(data);
  }

  // logowanie niczego nie tworzy, wiec 200 zamiast domyslnego dla POST 201
  @Post('login')
  @HttpCode(200)
  async login(
    @Body({ schema: credentialsSchema }) data: CredentialsDto,
    @Res({ passthrough: true }) response: Response,
  ) {
    const session = await this.authService.login(data);
    setAuthCookies(response, session);
    return session.user;
  }

  // frontend nie odczyta tokenu z ciasteczka, wiec pyta tutaj, kto jest zalogowany
  @Get('me')
  @UseGuards(AuthGuard)
  @ApiCookieAuth()
  me(@Req() request: AuthRequest) {
    return this.authService.me(request.userId);
  }

  @Post('refresh')
  @HttpCode(200)
  async refresh(
    @Cookies(REFRESH_COOKIE) refreshToken: string | undefined,
    @Res({ passthrough: true }) response: Response,
  ) {
    const session = await this.authService.refresh(refreshToken);
    setAuthCookies(response, session);
    return session.user;
  }

  // JavaScript strony nie usunie ciasteczka httpOnly, robi to serwer
  @Post('logout')
  @HttpCode(204)
  async logout(
    @Cookies(REFRESH_COOKIE) refreshToken: string | undefined,
    @Res({ passthrough: true }) response: Response,
  ) {
    await this.authService.logout(refreshToken);
    clearAuthCookies(response);
  }
}
