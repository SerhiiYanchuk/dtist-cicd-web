# КП1 — CI/CD. Хмарні обчислення

Статичний сайт (HTML + CSS) у контейнері nginx, який автоматично розгортається на AWS EC2:

```
git push → GitHub Actions (lint → build → push) → Docker Hub → Watchtower на EC2 → сайт оновлено
```

## Структура

| Файл | Призначення |
|---|---|
| `app/` | Вебзастосунок (index.html, style.css) |
| `Dockerfile` | Образ на базі `nginx:1.27-alpine` |
| `.github/workflows/ci-cd.yml` | Пайплайн: hadolint + htmlhint + stylelint, збирання й публікація образу |
| `scripts/vm-setup.sh` | Встановлення Docker на VM, запуск застосунку та watchtower |

## Локальний запуск

```bash
docker build -t dtist-cicd-web .
docker run --rm -p 8080:80 dtist-cicd-web
# http://localhost:8080
```

Лінтери: `npm install && npm run lint`.

## Секрети GitHub (Settings → Secrets and variables → Actions)

- `DOCKERHUB_USERNAME` — логін Docker Hub
- `DOCKERHUB_TOKEN` — Access Token з Docker Hub (Account settings → Personal access tokens, Read & Write)

## Розгортання на VM

```bash
scp -i key.pem scripts/vm-setup.sh ubuntu@<PUBLIC_DNS>:~
ssh -i key.pem ubuntu@<PUBLIC_DNS>
bash vm-setup.sh <dockerhub_username>
```

Образ: `https://hub.docker.com/r/<dockerhub_username>/dtist-cicd-web`
