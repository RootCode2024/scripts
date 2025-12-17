#!/bin/bash

# ═══════════════════════════════════════════════════════════════════
# 🚀 DEV MANAGER PRO - Gestionnaire de Projets de Développement
# ═══════════════════════════════════════════════════════════════════

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
NC='\033[0m'

# Configuration
PROJECTS_DIR=~/projects
BACKUPS_DIR=~/backups
REPOS_DIR=~/repos
PIDS_FILE=/tmp/dev-manager-pids.txt
LOG_DIR=/tmp/dev-manager-logs

# Créer les dossiers nécessaires
mkdir -p "$PROJECTS_DIR" "$BACKUPS_DIR" "$REPOS_DIR" "$LOG_DIR"

# ═══════════════════════════════════════════════════════════════════
# FONCTIONS UTILITAIRES
# ═══════════════════════════════════════════════════════════════════

show_header() {
    clear
    echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${WHITE}         🚀 DEV MANAGER PRO v2.0                           ${BLUE}║${NC}"
    echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

show_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

show_error() {
    echo -e "${RED}❌ $1${NC}"
}

show_info() {
    echo -e "${CYAN}ℹ️  $1${NC}"
}

show_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

press_enter() {
    echo ""
    read -p "Appuyez sur ENTRÉE pour continuer..."
}

# ═══════════════════════════════════════════════════════════════════
# MENU PRINCIPAL
# ═══════════════════════════════════════════════════════════════════

show_main_menu() {
    show_header
    echo -e "${GREEN}1.${NC}  Créer un nouveau projet"
    echo -e "${GREEN}2.${NC}  Gérer les bases de données"
    echo -e "${GREEN}3.${NC}  Cloner un projet depuis Git"
    echo -e "${GREEN}4.${NC}  Voir et lancer mes projets"
    echo -e "${GREEN}5.${NC}  Arrêter tous les services"
    echo -e "${GREEN}6.${NC}  Backup de projets"
    echo -e "${GREEN}7.${NC}  Todo / Notes"
    echo -e "${GREEN}0.${NC}  Quitter"
    echo ""
    read -p "Choisissez une option : " choice
    echo ""
}

# ═══════════════════════════════════════════════════════════════════
# 1. CRÉER UN NOUVEAU PROJET
# ═══════════════════════════════════════════════════════════════════

create_new_project() {
    show_header
    echo -e "${CYAN}═══ CRÉER UN NOUVEAU PROJET ═══${NC}"
    echo ""
    echo -e "${GREEN}1.${NC} API seulement"
    echo -e "${GREEN}2.${NC} Frontend seulement"
    echo -e "${GREEN}3.${NC} Full Stack (API + Frontend)"
    echo -e "${GREEN}0.${NC} Retour"
    echo ""
    read -p "Type de projet : " project_type
    
    case $project_type in
        1) create_api_project ;;
        2) create_frontend_project ;;
        3) create_fullstack_project ;;
        0) return ;;
        *) show_error "Option invalide" && press_enter ;;
    esac
}

create_api_project() {
    show_header
    echo -e "${CYAN}═══ CRÉER UN PROJET API ═══${NC}"
    echo ""
    echo -e "${GREEN}1.${NC} Laravel"
    echo -e "${GREEN}2.${NC} NestJS"
    echo -e "${GREEN}3.${NC} Express.js"
    echo -e "${GREEN}4.${NC} Fastify"
    echo -e "${GREEN}5.${NC} FastAPI (Python)"
    echo ""
    read -p "Framework API : " api_choice
    read -p "Nom du projet : " project_name
    
    if [ -z "$project_name" ]; then
        show_error "Nom de projet requis"
        press_enter
        return
    fi
    
    cd "$PROJECTS_DIR"
    
    case $api_choice in
        1)
            show_info "Création du projet Laravel..."
            laravel new "$project_name" || { show_error "Erreur lors de la création"; press_enter; return; }
            cd "$project_name"
            composer require laravel/sanctum predis/predis
            php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
            cp .env.example .env
            php artisan key:generate
            show_success "Projet Laravel créé : $PROJECTS_DIR/$project_name"
            ;;
        2)
            show_info "Création du projet NestJS..."
            npx @nestjs/cli new "$project_name" --package-manager npm || { show_error "Erreur lors de la création"; press_enter; return; }
            show_success "Projet NestJS créé : $PROJECTS_DIR/$project_name"
            ;;
        3)
            show_info "Création du projet Express.js..."
            mkdir -p "$project_name"
            cd "$project_name"
            npm init -y
            npm install express cors dotenv
            npm install --save-dev nodemon
            cat > index.js << 'EOF'
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
  res.json({ message: 'API Express.js en cours d\'exécution' });
});

app.listen(PORT, () => {
  console.log(`🚀 Serveur démarré sur http://localhost:${PORT}`);
});
EOF
            cat > .env << EOF
PORT=3001
NODE_ENV=development
EOF
            show_success "Projet Express.js créé : $PROJECTS_DIR/$project_name"
            ;;
        4)
            show_info "Création du projet Fastify..."
            mkdir -p "$project_name"
            cd "$project_name"
            npm init -y
            npm install fastify @fastify/cors dotenv
            npm install --save-dev nodemon
            cat > index.js << 'EOF'
const fastify = require('fastify')({ logger: true });
const cors = require('@fastify/cors');
require('dotenv').config();

fastify.register(cors);

fastify.get('/', async (request, reply) => {
  return { message: 'API Fastify en cours d\'exécution' };
});

const start = async () => {
  try {
    await fastify.listen({ port: process.env.PORT || 3001 });
  } catch (err) {
    fastify.log.error(err);
    process.exit(1);
  }
};

start();
EOF
            cat > .env << EOF
PORT=3001
NODE_ENV=development
EOF
            show_success "Projet Fastify créé : $PROJECTS_DIR/$project_name"
            ;;
        5)
            show_info "Création du projet FastAPI..."
            mkdir -p "$project_name"
            cd "$project_name"
            python3 -m venv venv
            source venv/bin/activate
            pip install fastapi uvicorn python-dotenv
            cat > main.py << 'EOF'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import os
from dotenv import load_dotenv

load_dotenv()

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def read_root():
    return {"message": "API FastAPI en cours d'exécution"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=int(os.getenv("PORT", 8000)))
EOF
            cat > .env << EOF
PORT=8000
ENVIRONMENT=development
EOF
            cat > requirements.txt << EOF
fastapi
uvicorn
python-dotenv
EOF
            show_success "Projet FastAPI créé : $PROJECTS_DIR/$project_name"
            ;;
        *)
            show_error "Option invalide"
            press_enter
            return
            ;;
    esac
    
    code "$PROJECTS_DIR/$project_name"
    press_enter
}

create_frontend_project() {
    show_header
    echo -e "${CYAN}═══ CRÉER UN PROJET FRONTEND ═══${NC}"
    echo ""
    echo -e "${GREEN}1.${NC} Nuxt.js (Vue 3)"
    echo -e "${GREEN}2.${NC} Vue.js (Vite)"
    echo -e "${GREEN}3.${NC} React (Vite)"
    echo -e "${GREEN}4.${NC} Angular"
    echo ""
    read -p "Framework Frontend : " frontend_choice
    read -p "Nom du projet : " project_name
    
    if [ -z "$project_name" ]; then
        show_error "Nom de projet requis"
        press_enter
        return
    fi
    
    cd "$PROJECTS_DIR"
    
    case $frontend_choice in
        1)
            show_info "Création du projet Nuxt.js..."
            npx nuxi@latest init "$project_name" || { show_error "Erreur lors de la création"; press_enter; return; }
            cd "$project_name"
            npm install @pinia/nuxt pinia axios
            show_success "Projet Nuxt.js créé : $PROJECTS_DIR/$project_name"
            ;;
        2)
            show_info "Création du projet Vue.js..."
            npm create vite@latest "$project_name" -- --template vue || { show_error "Erreur lors de la création"; press_enter; return; }
            cd "$project_name"
            npm install pinia axios
            show_success "Projet Vue.js créé : $PROJECTS_DIR/$project_name"
            ;;
        3)
            show_info "Création du projet React..."
            npm create vite@latest "$project_name" -- --template react || { show_error "Erreur lors de la création"; press_enter; return; }
            cd "$project_name"
            npm install axios react-router-dom
            show_success "Projet React créé : $PROJECTS_DIR/$project_name"
            ;;
        4)
            show_info "Création du projet Angular..."
            npx @angular/cli new "$project_name" --routing --style=scss || { show_error "Erreur lors de la création"; press_enter; return; }
            show_success "Projet Angular créé : $PROJECTS_DIR/$project_name"
            ;;
        *)
            show_error "Option invalide"
            press_enter
            return
            ;;
    esac
    
    code "$PROJECTS_DIR/$project_name"
    press_enter
}

create_fullstack_project() {
    show_header
    echo -e "${CYAN}═══ CRÉER UN PROJET FULL STACK ═══${NC}"
    echo ""
    read -p "Nom du projet (sans suffixe) : " base_name
    
    if [ -z "$base_name" ]; then
        show_error "Nom de projet requis"
        press_enter
        return
    fi
    
    # Créer le dossier parent
    mkdir -p "$PROJECTS_DIR/$base_name"
    
    echo ""
    echo -e "${YELLOW}Choix de l'API :${NC}"
    echo -e "${GREEN}1.${NC} Laravel"
    echo -e "${GREEN}2.${NC} NestJS"
    echo -e "${GREEN}3.${NC} Express.js"
    read -p "API : " api_choice
    
    echo ""
    echo -e "${YELLOW}Choix du Frontend :${NC}"
    echo -e "${GREEN}1.${NC} Nuxt.js"
    echo -e "${GREEN}2.${NC} Vue.js"
    echo -e "${GREEN}3.${NC} React"
    read -p "Frontend : " frontend_choice
    
    cd "$PROJECTS_DIR/$base_name"
    
    # Créer l'API
    case $api_choice in
        1)
            show_info "Création de l'API Laravel..."
            laravel new api
            cd api
            composer require laravel/sanctum predis/predis
            php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
            cp .env.example .env
            php artisan key:generate
            cd ..
            ;;
        2)
            show_info "Création de l'API NestJS..."
            npx @nestjs/cli new api --package-manager npm
            ;;
        3)
            show_info "Création de l'API Express.js..."
            mkdir -p api && cd api
            npm init -y
            npm install express cors dotenv
            npm install --save-dev nodemon
            cd ..
            ;;
    esac
    
    # Créer le Frontend
    case $frontend_choice in
        1)
            show_info "Création du Frontend Nuxt.js..."
            npx nuxi@latest init frontend
            cd frontend
            npm install @pinia/nuxt pinia axios
            cd ..
            ;;
        2)
            show_info "Création du Frontend Vue.js..."
            npm create vite@latest frontend -- --template vue
            cd frontend
            npm install pinia axios
            cd ..
            ;;
        3)
            show_info "Création du Frontend React..."
            npm create vite@latest frontend -- --template react
            cd frontend
            npm install axios react-router-dom
            cd ..
            ;;
    esac
    
    show_success "Projet Full Stack créé : $PROJECTS_DIR/$base_name"
    show_info "Structure : $base_name/api et $base_name/frontend"
    
    code "$PROJECTS_DIR/$base_name"
    press_enter
}

# ═══════════════════════════════════════════════════════════════════
# 2. GÉRER LES BASES DE DONNÉES
# ═══════════════════════════════════════════════════════════════════

manage_databases() {
    show_header
    echo -e "${CYAN}═══ GÉRER LES BASES DE DONNÉES ═══${NC}"
    echo ""
    echo -e "${GREEN}1.${NC} Créer une base de données MySQL"
    echo -e "${GREEN}2.${NC} Créer une base de données PostgreSQL"
    echo -e "${GREEN}3.${NC} Lister les bases de données"
    echo -e "${GREEN}4.${NC} Supprimer une base de données"
    echo -e "${GREEN}0.${NC} Retour"
    echo ""
    read -p "Choisissez une option : " db_choice
    
    case $db_choice in
        1) create_mysql_database ;;
        2) create_postgresql_database ;;
        3) list_databases ;;
        4) delete_database ;;
        0) return ;;
        *) show_error "Option invalide" && press_enter ;;
    esac
}

create_mysql_database() {
    read -p "Nom de la base de données : " db_name
    read -p "Utilisateur MySQL (root par défaut) : " db_user
    db_user=${db_user:-root}
    read -sp "Mot de passe MySQL : " db_pass
    echo ""
    
    mysql -u"$db_user" -p"$db_pass" -e "CREATE DATABASE IF NOT EXISTS $db_name CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        show_success "Base de données MySQL '$db_name' créée"
    else
        show_error "Erreur lors de la création de la base de données"
    fi
    
    press_enter
}

create_postgresql_database() {
    read -p "Nom de la base de données : " db_name
    read -p "Utilisateur PostgreSQL (postgres par défaut) : " db_user
    db_user=${db_user:-postgres}
    
    sudo -u postgres psql -c "CREATE DATABASE $db_name;" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        show_success "Base de données PostgreSQL '$db_name' créée"
    else
        show_error "Erreur lors de la création de la base de données"
    fi
    
    press_enter
}

list_databases() {
    echo ""
    echo -e "${YELLOW}Bases MySQL :${NC}"
    mysql -u root -p -e "SHOW DATABASES;" 2>/dev/null || show_error "Impossible de lister les bases MySQL"
    
    echo ""
    echo -e "${YELLOW}Bases PostgreSQL :${NC}"
    sudo -u postgres psql -c "\l" 2>/dev/null || show_error "Impossible de lister les bases PostgreSQL"
    
    press_enter
}

delete_database() {
    echo -e "${YELLOW}1.${NC} MySQL"
    echo -e "${YELLOW}2.${NC} PostgreSQL"
    read -p "Type de base : " db_type
    read -p "Nom de la base à supprimer : " db_name
    
    read -p "⚠️  Êtes-vous sûr de vouloir supprimer '$db_name' ? (oui/non) : " confirm
    if [ "$confirm" != "oui" ]; then
        show_warning "Suppression annulée"
        press_enter
        return
    fi
    
    case $db_type in
        1)
            mysql -u root -p -e "DROP DATABASE IF EXISTS $db_name;" 2>/dev/null
            show_success "Base de données MySQL '$db_name' supprimée"
            ;;
        2)
            sudo -u postgres psql -c "DROP DATABASE IF EXISTS $db_name;" 2>/dev/null
            show_success "Base de données PostgreSQL '$db_name' supprimée"
            ;;
    esac
    
    press_enter
}

# ═══════════════════════════════════════════════════════════════════
# 3. CLONER UN PROJET DEPUIS GIT
# ═══════════════════════════════════════════════════════════════════

clone_git_project() {
    show_header
    echo -e "${CYAN}═══ CLONER UN PROJET DEPUIS GIT ═══${NC}"
    echo ""
    read -p "URL du dépôt Git : " repo_url
    read -p "Nom du dossier (vide = nom par défaut) : " folder_name
    
    if [ -z "$repo_url" ]; then
        show_error "URL requise"
        press_enter
        return
    fi
    
    cd "$PROJECTS_DIR"
    
    if [ -z "$folder_name" ]; then
        git clone "$repo_url"
    else
        git clone "$repo_url" "$folder_name"
    fi
    
    if [ $? -eq 0 ]; then
        show_success "Projet cloné avec succès"
        
        # Détecter le type de projet et installer les dépendances
        if [ -n "$folder_name" ]; then
            project_dir="$folder_name"
        else
            project_dir=$(basename "$repo_url" .git)
        fi
        
        cd "$PROJECTS_DIR/$project_dir"
        
        # Laravel
        if [ -f "composer.json" ] && [ -f "artisan" ]; then
            show_info "Projet Laravel détecté, installation des dépendances..."
            composer install
            if [ -f ".env.example" ] && [ ! -f ".env" ]; then
                cp .env.example .env
                php artisan key:generate
            fi
        fi
        
        # Node.js
        if [ -f "package.json" ]; then
            show_info "Projet Node.js détecté, installation des dépendances..."
            npm install
        fi
        
        # Python
        if [ -f "requirements.txt" ]; then
            show_info "Projet Python détecté, création de l'environnement virtuel..."
            python3 -m venv venv
            source venv/bin/activate
            pip install -r requirements.txt
        fi
        
        code "$PROJECTS_DIR/$project_dir"
    else
        show_error "Erreur lors du clonage"
    fi
    
    press_enter
}

# ═══════════════════════════════════════════════════════════════════
# 4. VOIR ET LANCER MES PROJETS
# ═══════════════════════════════════════════════════════════════════

view_and_launch_projects() {
    show_header
    echo -e "${CYAN}═══ MES PROJETS ═══${NC}"
    echo ""
    
    # Scanner les projets
    projects=()
    for dir in "$PROJECTS_DIR"/*/ ; do
        if [ -d "$dir" ]; then
            projects+=("$(basename "$dir")")
        fi
    done
    
    if [ ${#projects[@]} -eq 0 ]; then
        show_warning "Aucun projet trouvé dans $PROJECTS_DIR"
        press_enter
        return
    fi
    
    echo -e "${YELLOW}Projets disponibles :${NC}"
    for i in "${!projects[@]}"; do
        echo -e "${GREEN}$((i+1)).${NC} ${projects[$i]}"
    done
    echo -e "${GREEN}0.${NC} Retour"
    echo ""
    read -p "Sélectionnez un projet : " project_choice
    
    if [ "$project_choice" == "0" ]; then
        return
    fi
    
    if [ "$project_choice" -gt 0 ] && [ "$project_choice" -le "${#projects[@]}" ]; then
        selected_project="${projects[$((project_choice-1))]}"
        launch_project "$selected_project"
    else
        show_error "Choix invalide"
        press_enter
    fi
}

launch_project() {
    local project=$1
    local project_path="$PROJECTS_DIR/$project"
    
    show_header
    echo -e "${CYAN}═══ LANCEMENT DE : $project ═══${NC}"
    echo ""
    
    # Détecter la structure du projet
    local has_api=false
    local has_frontend=false
    local api_type=""
    local frontend_type=""
    
    # Vérifier si c'est un projet full stack
    if [ -d "$project_path/api" ] && [ -d "$project_path/frontend" ]; then
        has_api=true
        has_frontend=true
        
        # Détecter le type d'API
        if [ -f "$project_path/api/artisan" ]; then
            api_type="laravel"
        elif [ -f "$project_path/api/nest-cli.json" ]; then
            api_type="nestjs"
        elif [ -f "$project_path/api/package.json" ]; then
            api_type="node"
        elif [ -f "$project_path/api/main.py" ]; then
            api_type="fastapi"
        fi
        
        # Détecter le type de frontend
        if [ -f "$project_path/frontend/nuxt.config.ts" ]; then
            frontend_type="nuxt"
        elif [ -f "$project_path/frontend/angular.json" ]; then
            frontend_type="angular"
        elif [ -f "$project_path/frontend/package.json" ]; then
            frontend_type="node"
        fi
    else
        # Projet simple
        if [ -f "$project_path/artisan" ]; then
            has_api=true
            api_type="laravel"
        elif [ -f "$project_path/nest-cli.json" ]; then
            has_api=true
            api_type="nestjs"
        elif [ -f "$project_path/nuxt.config.ts" ]; then
            has_frontend=true
            frontend_type="nuxt"
        elif [ -f "$project_path/angular.json" ]; then
            has_frontend=true
            frontend_type="angular"
        elif [ -f "$project_path/package.json" ]; then
            has_frontend=true
            frontend_type="node"
        fi
    fi
    
    # Ouvrir VS Code
    code "$project_path"
    sleep 2
    
    # Lancer les serveurs
    if [ "$has_api" = true ] && [ "$has_frontend" = true ]; then
        show_info "Lancement de l'API ($api_type) et du Frontend ($frontend_type)..."
        
        # Lancer l'API
        case $api_type in
            laravel)
                cd "$project_path/api"
                php artisan serve > "$LOG_DIR/${project}_api.log" 2>&1 &
                echo $! >> "$PIDS_FILE"
                show_success "API Laravel démarrée sur http://localhost:8000"
                ;;
            nestjs)
                cd "$project_path/api"
                npm run start:dev > "$LOG_DIR/${project}_api.log" 2>&1 &
                echo $! >> "$PIDS_FILE"
                show_success "API NestJS démarrée sur http://localhost:3000"
                ;;
            node)
                cd "$project_path/api"
                npm run dev > "$LOG_DIR/${project}_api.log" 2>&1 &
                echo $! >> "$PIDS_FILE"
                show_success "API Node.js démarrée"
                ;;
            fastapi)
                cd "$project_path/api"
                source venv/bin/activate
                uvicorn main:app --reload > "$LOG_DIR/${project}_api.log" 2>&1 &
                echo $! >> "$PIDS_FILE"
                show_success "API FastAPI démarrée sur http://localhost:8000"
                ;;
        esac
        
        sleep 2
        
        # Lancer le Frontend
        case $frontend_type in
            nuxt|angular|node)
                cd "$project_path/frontend"
                npm run dev > "$LOG_DIR/${project}_frontend.log" 2>&1 &
                echo $! >> "$PIDS_FILE"
                show_success "Frontend démarré sur http://localhost:3000"
                ;;
        esac
    elif [ "$has_api" = true ]; then
        show_info "Lancement de l'API ($api_type)..."
        case $api_type in
            laravel)
                cd "$project_path"
                php artisan serve > "$LOG_DIR/${project}.log" 2>&1 &
                echo $! >> "$PIDS_FILE"
                show_success "Laravel démarré sur http://localhost:8000"
                ;;
            nestjs|node)
                cd "$project_path"
                npm run dev > "$LOG_DIR/${project}.log" 2>&1 &
                echo $! >> "$PIDS_FILE"
                show_success "Serveur démarré"
                ;;
        esac
    elif [ "$has_frontend" = true ]; then
        show_info "Lancement du Frontend ($frontend_type)..."
        cd "$project_path"
        npm run dev > "$LOG_DIR/${project}.log" 2>&1 &
        echo $! >> "$PIDS_FILE"
        show_success "Frontend démarré"
    fi
    
    echo ""
    show_info "Logs disponibles dans : $LOG_DIR"
    press_enter
}

# ═══════════════════════════════════════════════════════════════════
# 5. ARRÊTER TOUS LES SERVICES
# ═══════════════════════════════════════════════════════════════════

stop_all_services() {
    show_header
    echo -e "${CYAN}═══ ARRÊT DES SERVICES ═══${NC}"
    echo ""
    
    if [ -f "$PIDS_FILE" ]; then
        show_info "Arrêt des processus enregistrés..."
        while read pid; do
            if ps -p $pid > /dev/null 2>&1; then
                kill $pid 2>/dev/null
                show_success "Processus $pid arrêté"
            fi
        done < "$PIDS_FILE"
        rm "$PIDS_FILE"
    fi
    
    # Arrêt forcé des serveurs connus
    show_info "Arrêt forcé des serveurs..."
    pkill -f "php artisan serve" 2>/dev/null
    pkill -f "npm run dev" 2>/dev/null
    pkill -f "uvicorn" 2>/dev/null
    
    show_success "Tous les services ont été arrêtés"
    press_enter
}

# ═══════════════════════════════════════════════════════════════════
# 6. BACKUP DE PROJETS
# ═══════════════════════════════════════════════════════════════════

backup_projects() {
    show_header
    echo -e "${CYAN}═══ BACKUP DE PROJETS ═══${NC}"
    echo ""
    
    projects=()
    for dir in "$PROJECTS_DIR"/*/ ; do
        if [ -d "$dir" ]; then
            projects+=("$(basename "$dir")")
        fi
    done
    
    if [ ${#projects[@]} -eq 0 ]; then
        show_warning "Aucun projet à sauvegarder"
        press_enter
        return
    fi
    
    echo -e "${YELLOW}Projets disponibles :${NC}"
    for i in "${!projects[@]}"; do
        echo -e "${GREEN}$((i+1)).${NC} ${projects[$i]}"
    done
    echo -e "${GREEN}0.${NC} Sauvegarder tous les projets"
    echo ""
    read -p "Sélectionnez un projet : " backup_choice
    
    if [ "$backup_choice" == "0" ]; then
        # Backup de tous les projets
        show_info "Création du backup de tous les projets..."
        backup_name="all_projects_$(date +%Y%m%d_%H%M%S).tar.gz"
        tar -czf "$BACKUPS_DIR/$backup_name" -C "$PROJECTS_DIR" . 2>/dev/null
        backup_size=$(du -h "$BACKUPS_DIR/$backup_name" | cut -f1)
        show_success "Backup créé : $BACKUPS_DIR/$backup_name ($backup_size)"
    elif [ "$backup_choice" -gt 0 ] && [ "$backup_choice" -le "${#projects[@]}" ]; then
        selected_project="${projects[$((backup_choice-1))]}"
        show_info "Création du backup de $selected_project..."
        backup_name="${selected_project}_$(date +%Y%m%d_%H%M%S).tar.gz"
        tar -czf "$BACKUPS_DIR/$backup_name" -C "$PROJECTS_DIR" "$selected_project" 2>/dev/null
        backup_size=$(du -h "$BACKUPS_DIR/$backup_name" | cut -f1)
        show_success "Backup créé : $BACKUPS_DIR/$backup_name ($backup_size)"
    else
        show_error "Choix invalide"
    fi
    
    press_enter
}

# ═══════════════════════════════════════════════════════════════════
# 7. TODO / NOTES
# ═══════════════════════════════════════════════════════════════════

manage_todos() {
    show_header
    echo -e "${CYAN}═══ TODO / NOTES ═══${NC}"
    echo ""
    echo -e "${GREEN}1.${NC} Ajouter une tâche"
    echo -e "${GREEN}2.${NC} Voir les tâches"
    echo -e "${GREEN}3.${NC} Marquer une tâche comme terminée"
    echo -e "${GREEN}4.${NC} Supprimer une tâche"
    echo -e "${GREEN}0.${NC} Retour"
    echo ""
    read -p "Choisissez une option : " todo_choice
    
    TODO_FILE="$HOME/.dev-manager-todos.txt"
    
    case $todo_choice in
        1)
            read -p "Nouvelle tâche : " new_todo
            if [ -n "$new_todo" ]; then
                echo "[ ] $(date +%Y-%m-%d) - $new_todo" >> "$TODO_FILE"
                show_success "Tâche ajoutée"
            fi
            press_enter
            manage_todos
            ;;
        2)
            if [ -f "$TODO_FILE" ]; then
                echo ""
                cat -n "$TODO_FILE"
            else
                show_info "Aucune tâche"
            fi
            echo ""
            press_enter
            manage_todos
            ;;
        3)
            if [ -f "$TODO_FILE" ]; then
                echo ""
                cat -n "$TODO_FILE"
                echo ""
                read -p "Numéro de la tâche : " task_num
                sed -i "${task_num}s/\[ \]/[✓]/" "$TODO_FILE"
                show_success "Tâche marquée comme terminée"
            else
                show_info "Aucune tâche"
            fi
            press_enter
            manage_todos
            ;;
        4)
            if [ -f "$TODO_FILE" ]; then
                echo ""
                cat -n "$TODO_FILE"
                echo ""
                read -p "Numéro de la tâche à supprimer : " task_num
                sed -i "${task_num}d" "$TODO_FILE"
                show_success "Tâche supprimée"
            else
                show_info "Aucune tâche"
            fi
            press_enter
            manage_todos
            ;;
        0)
            return
            ;;
        *)
            show_error "Option invalide"
            press_enter
            manage_todos
            ;;
    esac
}

# ═══════════════════════════════════════════════════════════════════
# BOUCLE PRINCIPALE
# ═══════════════════════════════════════════════════════════════════

main() {
    while true; do
        show_main_menu
        
        case $choice in
            1) create_new_project ;;
            2) manage_databases ;;
            3) clone_git_project ;;
            4) view_and_launch_projects ;;
            5) stop_all_services ;;
            6) backup_projects ;;
            7) manage_todos ;;
            0)
                show_header
                echo -e "${GREEN}👋 Au revoir !${NC}"
                echo ""
                exit 0
                ;;
            *)
                show_error "Option invalide"
                press_enter
                ;;
        esac
    done
}

# Lancer le programme
main