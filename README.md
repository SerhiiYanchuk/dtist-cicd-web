# dtist-cicd-web

Комп'ютерні практикуми з дисципліни «Тенденції розвитку інформаційних систем і технологій»:
- **КП1 — CI/CD. Хмарні обчислення:** статичний сайт у контейнері nginx, який автоматично розгортається на AWS EC2;
- **КП2 — Інфраструктура як код:** сервер і Security Group описані в Terraform (`terraform/`).

```
git push → GitHub Actions (lint → build → push) → Docker Hub → Watchtower на EC2 → сайт оновлено
```

## Структура

| Файл | Призначення |
|---|---|
| `app/` | Вебзастосунок (index.html, style.css) |
| `Dockerfile` | Образ на базі `nginx:1.27-alpine` |
| `.github/workflows/ci-cd.yml` | Пайплайн: hadolint + htmlhint + stylelint, збирання й публікація образу |
| `scripts/vm-setup.sh` | Встановлення Docker на VM, запуск застосунку та watchtower (КП1, вручну) |
| `terraform/` | Інфраструктура як код: EC2, Security Group, user_data (КП2) |
| `.github/workflows/terraform.yml` | Пайплайн Terraform: plan / apply / destroy |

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

## Інфраструктура (Terraform)

Один раз створити бакет S3 для стану Terraform і вписати його назву в `terraform/backend.hcl`:

```powershell
aws s3api create-bucket --bucket <bucket> --region eu-north-1 --create-bucket-configuration LocationConstraint=eu-north-1
aws s3api put-bucket-versioning --bucket <bucket> --versioning-configuration Status=Enabled
```

Далі:

```powershell
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars   # заповнити dockerhub_username і ssh_allowed_cidr
terraform init '-backend-config=backend.hcl'
terraform plan
terraform apply
terraform output app_url
terraform destroy
```

Сервер сам встановлює Docker і запускає контейнери через `user_data` (журнал: `/var/log/cloud-init-output.log`).

Пайплайн `terraform.yml` потребує:
- секретів `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` (і вже наявного `DOCKERHUB_USERNAME`);
- змінної репозиторію `SSH_ALLOWED_CIDR` (Settings → Secrets and variables → Actions → Variables).

| Подія | Що робить пайплайн |
|---|---|
| push у `main` зі змінами в `terraform/` | plan; apply, якщо є зміни |
| pull request | лише plan |
| Run workflow → `plan` / `apply` / `destroy` | вибрана дія вручну |
