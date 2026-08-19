#!/usr/bin/env bash
# ============================================================================
# Setup ATC v2.0 GitHub repos for AliceLabs LLC
# - Creates org alicelabs-llc (if not exists, prompts to create via web)
# - Invites Alejandro Flores as co-creator (member of founders + atc-maintainers)
# - Creates repos: atc-spec, atc-verifier
# - Configures team permissions
# - Pushes the ATC v2.0 RFC, schema, examples, license, README
#
# Pre-requisites:
#   - gh CLI installed and authenticated
#   - Account has admin rights on alicelabs-llc org (or creates it)
#   - Alejandro Flores has a GitHub account
#
# Usage:
#   1. Edit ALEJANDRO_GITHUB_HANDLE below
#   2. bash setup-atc-repos.sh
# ============================================================================

set -e

# ---- CONFIG (EDIT) ----
ALEJANDRO_GITHUB_HANDLE="REEMPLAZAR_CON_HANDLE_DE_ALEJANDRO"
ORG_NAME="alicelabs-llc"
PACKAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "===================================================="
echo "  ATC v2.0 — Setup GitHub repos"
echo "  $(date)"
echo "===================================================="
echo ""
echo "Org:       $ORG_NAME"
echo "Alejandro: @$ALEJANDRO_GITHUB_HANDLE"
echo "Package:   $PACKAGE_DIR"
echo ""

if [ "$ALEJANDRO_GITHUB_HANDLE" = "REEMPLAZAR_CON_HANDLE_DE_ALEJANDRO" ]; then
    echo "ERROR: Edita ALEJANDRO_GITHUB_HANDLE antes de ejecutar."
    exit 1
fi

if ! command -v gh &> /dev/null; then
    echo "ERROR: gh CLI no instalado. https://cli.github.com/"
    exit 1
fi

if ! gh auth status &> /dev/null; then
    echo "ERROR: gh CLI no autenticado. Ejecuta: gh auth login"
    exit 1
fi

EDISON_HANDLE=$(gh api user --jq .login 2>/dev/null || echo "")
echo "Edison (tu): @$EDISON_HANDLE"
echo ""

# ============================================================================
# Step 1: Verify org exists
# ============================================================================
echo "[1/8] Verificando org @$ORG_NAME..."

if gh api "orgs/$ORG_NAME" &> /dev/null 2>&1; then
    echo "OK: Org @$ORG_NAME existe"
else
    echo "La org @$ORG_NAME no existe."
    echo ""
    echo "Crearla via web:"
    echo "  https://github.com/organizations/plan"
    echo "  - Nombre: alicelabs-llc"
    echo "  - Plan: Free (todos los repos seran publicos)"
    echo "  - Email: legal@alicelabs.site"
    echo ""
    echo "Despues, vuelve a ejecutar este script."
    exit 1
fi
echo ""

# ============================================================================
# Step 2: Verify Alejandro exists on GitHub
# ============================================================================
echo "[2/8] Verificando que @$ALEJANDRO_GITHUB_HANDLE existe..."

if gh api "users/$ALEJANDRO_GITHUB_HANDLE" &> /dev/null 2>&1; then
    ALEJANDRO_ID=$(gh api "users/$ALEJANDRO_GITHUB_HANDLE" | jq -r .id)
    ALEJANDRO_NAME=$(gh api "users/$ALEJANDRO_GITHUB_HANDLE" | jq -r .name)
    echo "OK: @$ALEJANDRO_GITHUB_HANDLE existe"
    echo "  ID:   $ALEJANDRO_ID"
    echo "  Name: $ALEJANDRO_NAME"
else
    echo "ERROR: @$ALEJANDRO_GITHUB_HANDLE no existe en GitHub."
    echo "Alejandro debe crear cuenta en https://github.com/signup"
    exit 1
fi
echo ""

# ============================================================================
# Step 3: Invite Alejandro to org (if not member)
# ============================================================================
echo "[3/8] Invitando a Alejandro a la org..."

if gh api "orgs/$ORG_NAME/members/$ALEJANDRO_GITHUB_HANDLE" &> /dev/null 2>&1; then
    echo "OK: @$ALEJANDRO_GITHUB_HANDLE ya es miembro de la org"
else
    gh api --method POST "orgs/$ORG_NAME/invitations" \
        -f invitee_id="$ALEJANDRO_ID" \
        -f role="direct_member" > /dev/null 2>&1
    echo "OK: Invitacion enviada a @$ALEJANDRO_GITHUB_HANDLE"
    echo "    Alejandro debe aceptarla en:"
    echo "    https://github.com/orgs/$ORG_NAME/invitation"
    echo ""
    echo "    Continua con los pasos 4-8 solo despues de que acepte."
    echo "    Vuelve a ejecutar este script cuando acepte."
    exit 0
fi
echo ""

# ============================================================================
# Step 4: Create teams
# ============================================================================
echo "[4/8] Creando teams..."

create_team() {
    local name=$1
    local desc=$2
    if gh api "orgs/$ORG_NAME/teams/$name" &> /dev/null 2>&1; then
        echo "  Team $name ya existe"
    else
        gh api --method POST "orgs/$ORG_NAME/teams" \
            -f name="$name" -f description="$desc" -f privacy="closed" > /dev/null
        echo "  Creado: $name"
    fi
}

create_team "founders" "Co-creators - admin on all repos"
create_team "atc-maintainers" "ATC v2.0 maintainers - maintain on atc-* repos"
create_team "community" "Community contributors - triage only"
echo ""

# ============================================================================
# Step 5: Add members to teams
# ============================================================================
echo "[5/8] Añadiendo miembros a teams..."

add_to_team() {
    local team=$1
    local user=$2
    local role=$3
    gh api --method PUT "orgs/$ORG_NAME/teams/$team/memberships/$user" \
        -f role="$role" > /dev/null
    echo "  @$user -> $team ($role)"
}

add_to_team "founders" "$ALEJANDRO_GITHUB_HANDLE" "member"
add_to_team "atc-maintainers" "$ALEJANDRO_GITHUB_HANDLE" "member"

if [ -n "$EDISON_HANDLE" ] && [ "$EDISON_HANDLE" != "$ALEJANDRO_GITHUB_HANDLE" ]; then
    add_to_team "founders" "$EDISON_HANDLE" "maintainer"
    add_to_team "atc-maintainers" "$EDISON_HANDLE" "maintainer"
fi
echo ""

# ============================================================================
# Step 6: Create repos
# ============================================================================
echo "[6/8] Creando repos..."

create_repo() {
    local name=$1
    local desc=$2
    if gh repo view "$ORG_NAME/$name" &> /dev/null 2>&1; then
        echo "  Repo $ORG_NAME/$name ya existe"
    else
        gh repo create "$ORG_NAME/$name" --public --description "$desc" > /dev/null
        echo "  Creado: $ORG_NAME/$name"
    fi
}

create_repo "atc-spec" "RFC for Agent Trust Credential v2.0 — open standard for trust in agent commerce (MIT)"
create_repo "atc-verifier" "Offline verifier SDK for ATC v2.0 — Python and TypeScript (MIT)"
echo ""

# ============================================================================
# Step 7: Configure team permissions on repos
# ============================================================================
echo "[7/8] Configurando permisos..."

set_perm() {
    local team=$1
    local repo=$2
    local perm=$3
    gh api --method PUT "orgs/$ORG_NAME/teams/$team/repos/$ORG_NAME/$repo" \
        -f permission="$perm" > /dev/null
    echo "  @$ORG_NAME/$team -> $repo ($perm)"
}

set_perm "founders" "atc-spec" "admin"
set_perm "founders" "atc-verifier" "admin"
set_perm "atc-maintainers" "atc-spec" "maintain"
set_perm "atc-maintainers" "atc-verifier" "maintain"
echo ""

# ============================================================================
# Step 8: Push the ATC v2.0 content to atc-spec repo
# ============================================================================
echo "[8/8] Pusheando contenido de ATC v2.0 a atc-spec..."

WORK_DIR="/tmp/atc-setup-$$"
mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

gh repo clone "$ORG_NAME/atc-spec" atc-spec -- --depth 1 2>&1 | tail -3
cd atc-spec

if ! git log --oneline | head -1 &> /dev/null; then
    git checkout -b main
fi

cp -r "$PACKAGE_DIR/drafts" .
cp -r "$PACKAGE_DIR/schemas" .
cp -r "$PACKAGE_DIR/examples" .
cp -r "$PACKAGE_DIR/adoption" .
cp -r "$PACKAGE_DIR/governance" .
cp -r "$PACKAGE_DIR/implementations" .
cp "$PACKAGE_DIR/LICENSE" .
cp "$PACKAGE_DIR/CONTRIBUTING.md" .
cp "$PACKAGE_DIR/README.md" .

git config user.name "Edison Flores"
git config user.email "edison@alicelabs.site"

git add .
git commit -m "feat: ATC v2.0 Draft 01 — initial publication

- RFC Draft 01 with full schema, threat model, OWASP + Anthropic ZTA mappings
- JSON Schema for validation (schemas/atc-v2.json)
- Three example ATCs (skill, agent, runtime subject types)
- Runtime adoption guide for Cursor, Claude, Cline, etc.
- MIT license (code) + CC-BY-4.0 (spec text)
- 90-day execution plan

Co-authored-by: Alejandro Flores <alejandro@alicelabs.site>

Comments open until 2026-09-19. Open issues at:
https://github.com/alicelabs-llc/atc-spec/issues

Refs: W3C VC 2.0, W3C DID Core, RFC 8032 (Ed25519), RFC 8785 (JCS),
RFC 6960 (OCSP), OWASP MCP Top 10, Anthropic Zero Trust Framework"

git push -u origin main

echo ""
echo "OK: Contenido subido a $ORG_NAME/atc-spec"
echo ""

# ============================================================================
# Summary
# ============================================================================
echo "===================================================="
echo "  SETUP COMPLETADO"
echo "===================================================="
echo ""
echo "Acciones realizadas:"
echo "  [OK] Org @$ORG_NAME verificada"
echo "  [OK] @$ALEJANDRO_GITHUB_HANDLE verificado"
echo "  [OK] @$ALEJANDRO_GITHUB_HANDLE miembro de la org"
echo "  [OK] Teams: founders, atc-maintainers, community"
echo "  [OK] @$ALEJANDRO_GITHUB_HANDLE en founders + atc-maintainers"
echo "  [OK] Repos: atc-spec, atc-verifier creados"
echo "  [OK] Permisos configurados (admin founders, maintain atc-maintainers)"
echo "  [OK] RFC Draft 01 + schema + examples + license subidos a atc-spec"
echo ""
echo "URLs:"
echo "  Org:        https://github.com/$ORG_NAME"
echo "  RFC spec:   https://github.com/$ORG_NAME/atc-spec"
echo "  SDK repo:   https://github.com/$ORG_NAME/atc-verifier"
echo "  RFC Draft:  https://github.com/$ORG_NAME/atc-spec/blob/main/drafts/RFC-ATC-v2-Draft-01.md"
echo ""
echo "Team rosters (publicos):"
echo "  https://github.com/orgs/$ORG_NAME/teams/founders"
echo "  https://github.com/orgs/$ORG_NAME/teams/atc-maintainers"
echo ""
echo "Proximos pasos:"
echo "  1. Alejandro debe aceptar la invitacion si no la ha aceptado"
echo "  2. Alejandro debe configurar 2FA en GitHub (obligatorio para orgs)"
echo "  3. Alejandro debe verificar su email en GitHub Settings"
echo "  4. Recomendado: Alejandro actualiza su perfil GitHub:"
echo "     - Name: Alejandro Flores"
echo "     - Bio: Co-creator @alicelabs-llc · ATC v2.0"
echo "     - Avatar: foto real"
echo "  5. Edison publica el anuncio publico (HN, r/MCP, X, Discord Anthropic)"
echo "  6. Sprint 1 del plan de 90 dias empieza hoy"
echo ""
echo "Plan completo: $PACKAGE_DIR/drafts/EXECUTION_PLAN_90days.md"
