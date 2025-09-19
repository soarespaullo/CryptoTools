#!/bin/bash

# Cores ANSI
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m' # Sem cor

while true; do
    clear
    echo -e "${BLUE}"
    echo " ██████╗██████╗ ██████╗ ████████╗ ██████╗  ██████╗ ██╗     ███████╗"
    echo "██╔════╝██╔══██╗██╔══██╗╚══██╔══╝██╔═══██╗██╔═══██╗██║     ██╔════╝"
    echo "██║     ██████╔╝██████╔╝   ██║   ██║   ██║██║   ██║██║     █████╗  "
    echo "██║     ██╔═══╝ ██╔═══╝    ██║   ██║   ██║██║   ██║██║     ██╔══╝  "
    echo "╚██████╗██║     ██║        ██║   ╚██████╔╝╚██████╔╝███████╗███████╗"
    echo " ╚═════╝╚═╝     ╚═╝        ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚══════╝"
    echo -e "${NC}"
    echo -e "${YELLOW}🔐 CryptoTools — Gerenciador de volumes criptografados com LUKS${NC}\n"

    echo -e "${GREEN}Escolha uma opção:${NC}"
    echo "1) 🧱 Criar Volume Criptografado com LUKS"
    echo "2) 📦 Gerenciar Arquivo Criptografado com LUKS2 + Loopback"
    echo "3) 🛠️ Montar Automaticamente no Boot (LUKS sem LVM)"
    echo "4) 🔒 Desmontar e Fechar Volume Criptografado"
    echo "0) 🚪 Sair"
    echo -ne "${YELLOW}Digite sua opção [0-4]: ${NC}"
    read -r opcao

    case $opcao in
        1)
            echo -e "${RED}⚠️ ATENÇÃO!${NC}"
            echo "Isso irá sobrescrever permanentemente os dados no dispositivo."
            read -p "Digite YES em maiúsculas para continuar: " confirm
            if [[ "$confirm" != "YES" ]]; then
                echo -e "${RED}❌ Operação cancelada.${NC}"
                read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
                continue
            fi

            echo -e "${CYAN}🔧 Criando volume criptografado com LUKS...${NC}"
            read -p "Dispositivo (ex: /dev/sdX): " dispositivo
            read -p "Nome do mapeamento (ex: backup): " nome
            read -p "Label do volume (ex: Backup): " label
            read -p "Ponto de montagem (ex: /media/backup): " ponto

            sudo cryptsetup -y -v luksFormat "$dispositivo"
            sudo cryptsetup luksOpen "$dispositivo" "$nome"
            sudo mkfs.ext4 -L "$label" "/dev/mapper/$nome" > /tmp/mkfs.log
            sudo mkdir -p "$ponto"
            sudo mount "/dev/mapper/$nome" "$ponto"
            sudo chown -R $USER:$USER "$ponto"
            echo -e "${GREEN}✅ Volume montado em $ponto${NC}"
            echo "📄 Log técnico salvo em /tmp/mkfs.log"
            read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
            ;;

        2)
            echo -e "${CYAN}📦 Gerenciar Arquivo Criptografado com LUKS2 + Loopback${NC}"
            echo -e "${GREEN}Escolha uma ação:${NC}"
            echo "1) 🔓 Criar e montar volume"
            echo "2) 🔒 Desmontar e fechar volume"
            echo -ne "${YELLOW}Digite sua opção [1-2]: ${NC}"
            read -r subopcao

            case $subopcao in
                1)
                    echo -e "${RED}⚠️ Isso irá sobrescrever o arquivo .img${NC}"
                    read -p "Digite YES para continuar: " confirm
                    if [[ "$confirm" != "YES" ]]; then
                        echo -e "${RED}❌ Operação cancelada.${NC}"
                        read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
                        continue
                    fi

                    read -p "Nome do arquivo (ex: backup.img): " arquivo
                    read -p "Tamanho em GB (ex: 10): " tamanho
                    read -p "Nome do mapeamento (ex: volumeSeguro): " nome
                    read -p "Ponto de montagem (ex: /mnt): " ponto

                    dd if=/dev/zero of="$arquivo" bs=1G count="$tamanho"
                    sudo cryptsetup luksFormat "$arquivo"
                    sudo cryptsetup luksOpen "$arquivo" "$nome"
                    sudo mkfs.ext4 "/dev/mapper/$nome" > /tmp/mkfs_loopback.log
                    sudo mkdir -p "$ponto"
                    sudo mount "/dev/mapper/$nome" "$ponto"
                    sudo chown -R $USER:$USER "$ponto"
                    echo -e "${GREEN}✅ Volume montado em $ponto${NC}"
                    echo "📄 Log técnico salvo em /tmp/mkfs_loopback.log"
                    read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
                    ;;

                2)
                    read -p "Nome do mapeamento (ex: volumeSeguro): " nome
                    read -p "Ponto de montagem (ex: /mnt): " ponto

                    sudo umount "$ponto"
                    sudo cryptsetup luksClose "$nome"
                    echo -e "${GREEN}🔒 Volume desmontado e fechado com sucesso.${NC}"
                    read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
                    ;;
                *)
                    echo -e "${RED}❌ Opção inválida!${NC}"
                    read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
                    ;;
            esac
            ;;

        3)
            echo -e "${CYAN}🛠️ Configurando montagem automática no boot...${NC}"
            read -p "UUID do dispositivo criptografado: " uuid
            read -p "Nome do mapeamento (ex: backup): " nome
            read -p "Ponto de montagem (ex: /media/backup): " ponto

            echo "$uuid $nome none luks" | sudo tee -a /etc/crypttab
            echo "/dev/mapper/$nome $ponto ext4 defaults 0 2" | sudo tee -a /etc/fstab
            sudo mkdir -p "$ponto"
            echo -e "${GREEN}✅ Configuração adicionada ao /etc/crypttab e /etc/fstab${NC}"
            read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
            ;;

        4)
            echo -e "${CYAN}🔒 Desmontar e fechar volume criptografado...${NC}"
            read -p "Nome do mapeamento (ex: backup ou volumeSeguro): " nome
            read -p "Ponto de montagem (ex: /mnt ou /media/backup): " ponto

            sudo umount "$ponto"
            sudo cryptsetup luksClose "$nome"
            echo -e "${GREEN}✅ Volume desmontado e fechado com sucesso.${NC}"
            read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
            ;;

        0)
            echo -e "${YELLOW}👋 Saindo... até a próxima!${NC}"
            exit 0
            ;;

        *)
            echo -e "${RED}❌ Opção inválida!${NC}"
            read -n 1 -s -r -p "Pressione qualquer tecla para voltar ao menu..."
            ;;
    esac
done

