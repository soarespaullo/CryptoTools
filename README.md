## 🔐 CryptoTools

CryptoTools é um utilitário interativo em Bash para gerenciar volumes criptografados com cryptsetup usando o padrão LUKS. Ideal para usuários Linux que desejam proteger dados em partições físicas ou arquivos .img, o script oferece uma interface amigável com cores, emojis e validações para facilitar tarefas críticas de segurança.

## 📦 Funcionalidades
- 🧱 Criar volumes criptografados com LUKS Crie partições seguras com senha e formatação automática.

- 📂 Criptografar arquivos individuais com LUKS2 + loopback Proteja arquivos .img como volumes montáveis.

- 🛠️ Montar automaticamente no boot (sem LVM) Configure /etc/crypttab e /etc/fstab com UUID para automação.

- 🔒 Desmontar e fechar volumes criptografados Libere e feche volumes com segurança após o uso.

- 🎨 Interface visual com cores e emojis Experiência de terminal mais intuitiva e agradável.

## 🚀 Como usar

Clone o repositório:

```
git clone https://github.com/seuusuario/CryptoTools.git
cd CryptoTools
```

Torne o script executável:

```
chmod +x cryptotools.sh
```

Execute:

``` 
./cryptotools.sh
```

## 📷 Captura de tela

```
🔐 CryptoTools — Gerenciador de volumes criptografados com LUKS

1) 🧱 Criar Volume Criptografado com LUKS
2) 📦 Gerenciar Arquivo Criptografado com LUKS2 + Loopback
3) 🛠️ Montar Automaticamente no Boot (LUKS sem LVM)
4) 🔒 Desmontar e Fechar Volume Criptografado
0) 🚪 Sair
```

## 📄 Requisitos

- Linux com suporte ao `cryptsetup`

- Permissões de administrador (`sudo`)

- Utilitários: `cryptsetup`, `mkfs.ext4`, `dd`

## 🧠 Aviso de segurança

Este script sobrescreve dados em dispositivos e arquivos. Use com cautela e sempre faça backup antes de qualquer operação.
