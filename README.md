# 🎬 Veeam Tape Expired Control

[![PowerShell](https://img.shields.io/badge/PowerShell-7+-blue.svg)](https://github.com/PowerShell/PowerShell)
[![Veeam](https://img.shields.io/badge/Veeam-Backup--11+-green.svg)](https://www.veeam.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Last Updated](https://img.shields.io/badge/Last%20Updated-2026-orange.svg)](https://github.com/julianscunha/Veeam.Tape.Expired.Control)
[![GitHub](https://img.shields.io/github/stars/julianscunha/Veeam.Tape.Expired.Control?style=social)](https://github.com/julianscunha/Veeam.Tape.Expired.Control)

## 📋 Descrição

Script de automação PowerShell para gerenciar e remover **fitas de backup expiradas** do Veeam Backup & Replication. Este script identifica fitas que ultrapassaram sua data de expiração, solicita confirmação do usuário e remove-as de forma segura dos Media Pools.

### ✨ Características

- ✅ Suporte completo a Veeam Backup & Replication
- ✅ Verificação por Media Pool
- ✅ Validação de data de expiração
- ✅ Desprotecção automática antes da remoção
- ✅ Logging detalhado de todas as operações
- ✅ Confirmação de segurança antes de remover fitas
- ✅ Tratamento de erros robusto

---

## 🚀 Pré-requisitos

- **PowerShell 5.0+** (recomendado 7.0+)
- **Veeam Backup & Replication 11.0+** instalado
- **Módulo Veeam.Backup.PowerShell** disponível
- **Permissões administrativas** no servidor Veeam
- **Acesso ao catálogo de fitas** do Veeam

### Verificar Versão do PowerShell

```powershell
$PSVersionTable.PSVersion
```

### Verificar Módulo Veeam

```powershell
Get-Module -ListAvailable -Name Veeam.Backup.PowerShell
```

---

## 📦 Instalação

1. **Clone o repositório:**

```bash
git clone https://github.com/julianscunha/Veeam.Tape.Expired.Control.git
cd Veeam.Tape.Expired.Control
```

2. **Configure o caminho do log** (opcional):

Edite o arquivo `vbr_tape_expired_remove.ps1` e altere a variável `$log`:

```powershell
$log = "C:\temp\tape_expired_remove.log"
```

---

## 🔧 Como Usar

### Execução Básica

```powershell
# Executar o script
 .\vbr_tape_expired_remove.ps1
```

### Execução com PowerShell 7+

```powershell
pwsh -File .\vbr_tape_expired_remove.ps1
```

### Com Permissões Administrativas (Recomendado)

```powershell
Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PWD\vbr_tape_expired_remove.ps1`"" -Verb RunAs
```

---

## 📖 Fluxo de Execução

```
1. Importar módulo Veeam.Backup.PowerShell
2. Obter todos os Media Pools disponíveis
3. Para cada Media Pool:
   └─ Solicitar confirmação do usuário (S/N)
   └─ Listar fitas expiradas
   └─ Solicitar confirmação para remover (S/N)
   └─ Desproteger fitas (Disable-VBRTapeProtection)
   └─ Remover fitas (Remove-VBRTapeMedium)
   └─ Registrar resultado no log
4. Exibir resumo final
```

---

## 📝 Logs

Os logs são salvos em: `C:\temp\tape_expired_remove.log`

### Exemplo de Saída do Log

```
05/11/2024 14:30:45
===== INÍCIO DA EXECUÇÃO =====
Pool: Default Pool | Verificar: S
Fitas expiradas no pool Default Pool:
SUCESSO: TAPE-001 removida do pool Default Pool
SUCESSO: TAPE-002 removida do pool Default Pool
===== RESUMO FINAL =====
TAPE-001
TAPE-002
===== FIM DA EXECUÇÃO =====
```

---

## ⚙️ Configuração

### Variáveis Principais

```powershell
$log = "C:\temp\tape_expired_remove.log"  # Caminho do arquivo de log
```

### Critérios de Fita Expirada

Uma fita é considerada expirada quando:

- `ProtectedBySoftware` = $true
- `ExpirationDate` ≠ $null
- `ExpirationDate` ≤ Data Atual

---

## 🛡️ Segurança

### Boas Práticas

⚠️ **IMPORTANTE**: Este script realiza **operações destrutivas**. Siga estas práticas:

1. **Sempre fazer backup** do catálogo Veeam antes de executar
2. **Testar em ambiente de desenvolvimento** primeiro
3. **Manter logs** para auditoria e rastreamento
4. **Executar manualmente** com confirmação do usuário
5. **Verificar permissões** antes de executar
6. **Revisar fitas expiradas** antes de confirmar remoção

### Permissões Necessárias

- Acesso administrativo ao servidor Veeam
- Permissão de leitura/escrita no catálogo de fitas
- Permissão para criar logs em `C:\temp\`

---

## 🐛 Tratamento de Erros

O script inclui tratamento robusto de erros:

```powershell
try {
    Disable-VBRTapeProtection -Medium $t
    Remove-VBRTapeMedium -Medium $t -Confirm:$false
    # Registrar sucesso
}
catch {
    # Registrar erro no log e continuar
}
```

### Erros Comuns

| Erro | Solução |
|------|---------|
| `Módulo Veeam não encontrado` | Instalar/adicionar Veeam ao PATH |
| `Permissão negada` | Executar como administrador |
| `Pool não encontrado` | Verificar conectividade com servidor Veeam |
| `Arquivo de log não criado` | Criar pasta `C:\temp\` ou alterar `$log` |

---

## 📊 Monitoramento

### Verificar Fitas Expiradas Manualmente

```powershell
Import-Module Veeam.Backup.PowerShell
$Pools = Get-VBRTapeMediaPool
foreach ($pool in $Pools) {
    Get-VBRTapeMedium -MediaPool $pool | Where-Object { $_.ExpirationDate -le (Get-Date) }
}
```

### Agendar Execução com Task Scheduler

```powershell
# PowerShell
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\path\to\vbr_tape_expired_remove.ps1"
$trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 2am
Register-ScheduledTask -Action $action -Trigger $trigger -TaskName "Veeam Tape Cleanup" -Description "Remove fitas de backup expiradas"
```

---

## 🤝 Contribuindo

Contribuições são bem-vindas! Por favor:

1. Faça um Fork do repositório
2. Crie uma branch para sua feature (`git checkout -b feature/MinhaFeature`)
3. Commit suas mudanças (`git commit -m 'Adiciona MinhaFeature'`)
4. Push para a branch (`git push origin feature/MinhaFeature`)
5. Abra um Pull Request

---

## 📜 Licença

Este projeto está licenciado sob a Licença MIT - veja o arquivo [LICENSE](LICENSE) para detalhes.

---

## 📞 Suporte

Para dúvidas ou problemas:

- 📧 Abra uma [issue](https://github.com/julianscunha/Veeam.Tape.Expired.Control/issues)
- 🔗 Consulte a [documentação Veeam](https://www.veeam.com/documentation-guides-datasheets.html)

---

## 🙏 Créditos

Desenvolvido por [julianscunha](https://github.com/julianscunha)

**Última atualização:** 2026-03-25