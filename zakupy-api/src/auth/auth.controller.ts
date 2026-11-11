import {
  Body,
  Controller,
  Get,
  HttpCode,
  Post,
  Req,
  Res,
  UseGuards,
} from '@nestjs/common';
import { ApiCookieAuth } from '@nestjs/swagger';
import type { Response } from 'express';
import { clearAuthCookies, setAuthCookies } from './auth.cookies.js';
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
    setAuthCookies(response, session.accessToken);
    return session.user;
  }

  // frontend nie odczyta tokenu z ciasteczka, wiec pyta tutaj, kto jest zalogowany
  @Get('me')
  @UseGuards(AuthGuard)
  @ApiCookieAuth()
  me(@Req() request: AuthRequest) {
    return this.authService.me(request.userId);
  }

  // JavaScript strony nie usunie ciasteczka httpOnly, robi to serwer
  @Post('logout')
  @HttpCode(204)
  logout(@Res({ passthrough: true }) response: Response) {
    clearAuthCookies(response);
  }
}
