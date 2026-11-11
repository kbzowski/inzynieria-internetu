import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { AppModule } from '../src/app.module.js';
import { appOptions, configureApp } from '../src/app.setup.js';
import { PrismaService } from '../src/prisma/prisma.service.js';

describe('API listy zakupów', () => {
  let app: NestExpressApplication;

  // cala aplikacja z tymi samymi ustawieniami co w main.ts, ale bez nasluchiwania na porcie
  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>(appOptions);
    configureApp(app);
    await app.init();
  });

  beforeEach(async () => {
    await app.get(PrismaService).user.deleteMany();
  });

  afterAll(async () => {
    await app.close();
  });

  // agent zapamietuje ciasteczka z odpowiedzi i odsyla je jak przegladarka
  async function login(email = 'ala@example.com') {
    const agent = request.agent(app.getHttpServer());
    const credentials = { email, password: 'haslo1234' };
    await agent.post('/auth/register').send(credentials).expect(201);
    await agent.post('/auth/login').send(credentials).expect(200);
    return agent;
  }

  // z naglowka "refresh_token=...; Path=/auth; ..." do odeslania wystarczy pierwsza czesc
  function refreshCookie(response: request.Response) {
    const cookies = response.get('Set-Cookie') ?? [];
    return cookies
      .find((cookie) => cookie.startsWith('refresh_token='))!
      .split(';')[0];
  }

  it('bez ciasteczka z tokenem odpowiada 401', async () => {
    await request(app.getHttpServer()).get('/items').expect(401);
  });

  it('logowanie ustawia ciasteczka httpOnly i zwraca użytkownika', async () => {
    await request(app.getHttpServer())
      .post('/auth/register')
      .send({ email: 'ala@example.com', password: 'haslo1234' });
    const response = await request(app.getHttpServer())
      .post('/auth/login')
      .send({ email: 'ala@example.com', password: 'haslo1234' })
      .expect(200);

    expect(response.body).toMatchObject({ email: 'ala@example.com' });
    expect(response.body.accessToken).toBeUndefined();
    const [accessCookie, refreshCookie] = response.get('Set-Cookie') ?? [];
    expect(accessCookie).toContain('access_token=');
    expect(accessCookie).toContain('HttpOnly');
    expect(accessCookie).toContain('SameSite=Strict');
    expect(refreshCookie).toContain('refresh_token=');
    expect(refreshCookie).toContain('HttpOnly');
    expect(refreshCookie).toContain('SameSite=Strict');
    expect(refreshCookie).toContain('Path=/auth');
  });

  it('dodaje produkt i pokazuje go na liście', async () => {
    const agent = await login();
    await agent.post('/items').send({ name: '  Mleko ' }).expect(201);

    const response = await agent.get('/items').expect(200);
    expect(response.body).toMatchObject([{ name: 'Mleko', bought: false }]);
  });

  it('odrzuca złe dane kodem 400', async () => {
    const agent = await login();
    const response = await agent.post('/items').send({ name: 42 }).expect(400);
    expect(response.body.message).toEqual([
      'name: Invalid input: expected string, received number',
    ]);
  });

  it('nie przyjmuje danych z formularza HTML', async () => {
    const agent = await login();
    await agent.post('/items').type('form').send({ name: 'Mleko' }).expect(400);
  });

  it('odpowiada 404 na produkt innego użytkownika', async () => {
    const ala = await login('ala@example.com');
    const created = await ala
      .post('/items')
      .send({ name: 'Mleko' })
      .expect(201);
    await ala.get(`/items/${created.body.id}`).expect(200);

    const ola = await login('ola@example.com');
    await ola.get(`/items/${created.body.id}`).expect(404);
  });

  it('obsługuje /items/summary mimo trasy /items/:id', async () => {
    const agent = await login();
    await agent.post('/items').send({ name: 'Mleko' });
    const bread = await agent.post('/items').send({ name: 'Chleb' });
    await agent.patch(`/items/${bread.body.id}`).send({ bought: true });

    const response = await agent.get('/items/summary').expect(200);
    expect(response.body).toEqual({ total: 2, left: 1 });
  });

  it('wymienia refresh token i odrzuca stary', async () => {
    await request(app.getHttpServer())
      .post('/auth/register')
      .send({ email: 'ala@example.com', password: 'haslo1234' });
    // bez agenta, zeby ten sam refresh token mozna bylo wyslac drugi raz
    const loginResponse = await request(app.getHttpServer())
      .post('/auth/login')
      .send({ email: 'ala@example.com', password: 'haslo1234' });
    const oldCookie = refreshCookie(loginResponse);

    const refreshed = await request(app.getHttpServer())
      .post('/auth/refresh')
      .set('Cookie', oldCookie)
      .expect(200);
    await request(app.getHttpServer())
      .post('/auth/refresh')
      .set('Cookie', oldCookie)
      .expect(401);
    await request(app.getHttpServer())
      .post('/auth/refresh')
      .set('Cookie', refreshCookie(refreshed))
      .expect(200);
  });

  it('po wylogowaniu odrzuca zapytania', async () => {
    const agent = await login();
    await agent.get('/auth/me').expect(200);
    await agent.post('/auth/logout').expect(204);
    await agent.get('/auth/me').expect(401);
    await agent.post('/auth/refresh').expect(401);
  });
});
