# BMU1208 Seri 4 - Kisisel Portfolyo + DevOps

Öğrenci: Amir Sheikh  
Okul No: 24080410155  
Repo: `https://github.com/Amir-Sheikhh/portfolyo`  
Canlı URL: `https://amir-sheikhh.github.io/portfolyo/`  
Demo: [`docs/demo-video.md`](docs/demo-video.md)

[![CI](https://github.com/Amir-Sheikhh/portfolyo/actions/workflows/ci.yml/badge.svg)](https://github.com/Amir-Sheikhh/portfolyo/actions/workflows/ci.yml)
[![Deploy Fly.io](https://github.com/Amir-Sheikhh/portfolyo/actions/workflows/fly-deploy.yml/badge.svg)](https://github.com/Amir-Sheikhh/portfolyo/actions/workflows/fly-deploy.yml)

Production odakli kisisel portfolyo sitesi. Proje yalnizca bir arayuz teslimi degil; Docker, Compose, CI/CD, DevSecOps quality gate, `/health`, structured log, deploy dokumani ve observability kanitlariyla birlikte hazirlandi.

## Teslim Ozeti

| Kriter | Kanit |
| --- | --- |
| GitHub repo public | `https://github.com/Amir-Sheikhh/portfolyo` |
| Canli URL HTTP 200 + HTTPS | `https://amir-sheikhh.github.io/portfolyo/` |
| Health endpoint | `https://amir-sheikhh.github.io/portfolyo/health` ve [`public/health`](public/health) |
| Custom domain + SSL | GitHub Pages HTTPS hazir; custom domain icin Fly.io/Coolify dokumani: [`docs/deployment.md`](docs/deployment.md) |
| Lighthouse 4 kategori 90+ | Rapor: [`docs/lighthouse.report.html`](docs/lighthouse.report.html), ozet: [`docs/lighthouse-summary.json`](docs/lighthouse-summary.json) |
| 7 mecburi portfolyo bolumu | Hero, Projeler, Skills, Deneyim, Egitim, Hobiler, Iletisim: [`src/index.html`](src/index.html) |
| GitHub Actions yesil | CI + Security gate: [`.github/workflows/ci.yml`](.github/workflows/ci.yml), Pages deploy: [`.github/workflows/pages.yml`](.github/workflows/pages.yml) |
| DevSecOps quality gate | Local secret scan, Gitleaks, Semgrep, Trivy, CRITICAL block |
| Docker + Compose | [`Dockerfile`](Dockerfile), [`docker-compose.yml`](docker-compose.yml), [`nginx.conf`](nginx.conf) |
| 5dk demo video | Repo icinde demo akisi: [`docs/demo-video.md`](docs/demo-video.md) |
| AI Kullanim Beyani | README icinde `AI Kullanim Beyani` bolumu |
| Better Stack uptime monitor | Monitor hedefleri: [`docs/observability.md`](docs/observability.md), status sayfasi: `/status.html` |
| Sinif kanali mesaji | README sonunda hazir mesaj var |

## Portfolyo Icerigi

- Hero: ad, rol, 2-3 cumle pitch, CTA ve CV linki
- Projeler: 3 proje, pitch, tech stack, GitHub/case-study linki, canli sayfa ve katki aciklamasi
- Skills: kategori bazli ve durust seviye etiketleri
- Deneyim: freelance, takim projesi ve acik kaynak pratikleri
- Egitim: Bulent Ecevit Universitesi Bilgisayar Muhendisligi, GPA ve ilgili dersler
- Hobiler: teknik merak ve insan tarafi sinyalleri
- Iletisim: email, LinkedIn, GitHub

## Calistirma

```bash
npm ci
npm run dev
```

Lokal adres: `http://localhost:4321`

Production build ve kontrol:

```bash
npm run ci
npm run preview
```

Preview adresi: `http://localhost:8080`

## Docker

```bash
docker compose up --build
curl http://localhost:8080/health
```

Beklenen health cevabi:

```json
{"status":"ok","service":"portfolyo","version":"1.0.0"}
```

Runtime Nginx access loglari JSON formatindadir:

```json
{"time":"2026-04-27T12:00:00+00:00","remote_addr":"127.0.0.1","request":"GET / HTTP/1.1","status":200,"body_bytes_sent":1024,"request_time":0.001}
```

## CI/CD ve Security Gate

`npm run ci` su adimlari calistirir:

- `npm run lint`
- `npm run secret-scan`
- `npm test`
- `npm run build`
- `npm run link-check`

GitHub Actions ek kalite kapilari:

- Gitleaks secret scan
- Semgrep SAST
- Trivy filesystem scan: `CRITICAL,HIGH` bulgulari bloklar
- Docker image build + GHCR publish
- Trivy image scan: `CRITICAL` bulgulari bloklar

Yapay security gate testi icin throwaway branch uzerinde:

```bash
echo "const password = 'replace-with-real-test-secret-only-in-a-throwaway-branch';" > fake-secret.js
git add fake-secret.js && git commit -m "test: trigger secret scanner"
```

Bu test branch'i push edildiginde Gitleaks/secret scan kirmiziya dusmelidir. Test bittikten sonra branch silinir.

## Deploy

### Fly.io

```bash
flyctl auth login
flyctl launch --copy-config --name amir-sheikh-portfolyo
flyctl deploy
flyctl certs add amir-sheikh.dev
```

GitHub Actions deploy icin repo secret:

- `FLY_API_TOKEN`

### VPS + Coolify

1. Hetzner CX22 Ubuntu LTS sunucu ac.
2. Coolify kur.
3. GitHub repo baglantisini Coolify'a ekle.
4. Build type olarak Dockerfile sec.
5. Domaini Cloudflare DNS ile sunucuya yonlendir.
6. SSL sertifikasini etkinlestir.
7. Healthcheck path: `/health`.

Ayrintili deploy kontrol listesi: [`docs/deployment.md`](docs/deployment.md)

## Lighthouse Hedefleri

- Performance: 95+
- Accessibility: 95+
- Best Practices: 95+
- SEO: 95+
- LCP: < 2.5s
- CLS: < 0.1

Kontrol komutu:

```bash
npm run build
npm run preview
npx lighthouse http://localhost:8080 --view
```

## Observability

Better Stack uptime monitor hedefi:

- URL: `https://amir-sheikh.dev/health`
- Method: GET
- Expected status: `200`
- Body contains: `"status":"ok"`
- Alert: email
- Public status page: enabled

Repo ici status sayfasi: `https://amir-sheikhh.github.io/portfolyo/status.html`  
Detaylar: [`docs/observability.md`](docs/observability.md)

## Mimari

```mermaid
flowchart LR
  Dev[Developer] --> Git[GitHub Public Repo]
  Git --> CI[GitHub Actions]
  CI --> Lint[Lint + Tests + Link Check]
  CI --> Sec[Gitleaks + Semgrep + Trivy]
  CI --> Build[Static Build]
  Build --> Img[Docker Multi-stage Image]
  Img --> GHCR[GitHub Container Registry]
  Img --> Deploy[Fly.io veya Coolify]
  Deploy --> Nginx[Nginx Runtime]
  Nginx --> Site[Portfolio]
  Nginx --> Health[/health]
  Nginx --> Logs[Structured JSON Logs]
  Better[Better Stack] --> Health
```

## AI Kullanim Beyani

Bu projede AI araci; gereksinimleri checklist'e cevirmek, ilk dosya yapisini hizli olusturmak, README ve DevOps dokumantasyonunu duzenlemek, test/lint/security kontrol kapsamlarini gozden gecirmek icin yardimci olarak kullanildi. Kodun, deploy adimlarinin, linklerin ve nihai teslimin sorumlulugu proje sahibi Amir Sheikh'e aittir.

## Sinif Kanali Mesaji

```text
Amir Sheikh - 24080410155
Portfolyo URL: https://amir-sheikhh.github.io/portfolyo/
Repo URL: https://github.com/Amir-Sheikhh/portfolyo
Demo: docs/demo-video.md
```
