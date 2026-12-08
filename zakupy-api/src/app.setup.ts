import {
  type NestApplicationOptions,
  StandardSchemaValidationPipe,
} from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import cookieParser from 'cookie-parser';
import { ACCESS_COOKIE } from './auth/auth.cookies.js';
import { env } from './env.js';

// opcje podawane przy tworzeniu aplikacji (NestFactory.create)
export const appOptions: NestApplicationOptions = {
  routeConflictPolicy: { shadow: 'warn' },
  routeResolutionStrategy: 'specificity',
  // domyslnie Nest czyta tez formularze HTML; tutaj tylko JSON (opis w README, krok 11)
  bodyParser: false,
};

// ustawienia calej aplikacji w jednym miejscu, uzyja ich tez testy
export function configureApp(app: NestExpressApplication) {
  app.useBodyParser('json');
  // odczytuje naglowek Cookie do request.cookies, z ktorego korzysta AuthGuard
  app.use(cookieParser());
  // sprawdza parametry, ktore maja schemat w dekoratorze (@Body({ schema }) itp.)
  app.useGlobalPipes(new StandardSchemaValidationPipe());
  // przegladarka pozwoli czytac odpowiedzi tylko stronie z tego adresu,
  // a credentials pozwala tej stronie wysylac ciasteczka z tokenami
  app.enableCors({ origin: env.FRONTEND_URL, credentials: true });
  // Ctrl+C wywola onModuleDestroy, a PrismaService zamknie polaczenie z baza
  app.enableShutdownHooks();

  // dokumentacja API pod /docs, opis tras i schematow z kodu
  const config = new DocumentBuilder()
    .setTitle('Zakupy API')
    .addCookieAuth(ACCESS_COOKIE)
    .build();
  SwaggerModule.setup('docs', app, () =>
    SwaggerModule.createDocument(app, config),
  );
}
