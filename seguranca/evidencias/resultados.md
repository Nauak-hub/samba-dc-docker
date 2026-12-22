# Resultados — Etapa 07: Políticas de grupo e segurança

**Responsável:** JOÃO VICTOR ALMEIDA SANTOS PASCON  
**Ambiente:** CLIENTE01, domínio `lab.test`, controlador `dc1.lab.test`.  
**Data das capturas:** 17/12/2026.

## Aplicação das políticas

| Evidência | Resultado observado |
|---|---|
| [01 — GPMC](01-politicas-grupo.png) | Duas GPOs presentes na árvore do domínio; vínculo da GPO de wallpaper à OU Administrativo habilitado, não forçado, filtro Authenticated Users. |
| [02 — Financeiro](02-restricao-financeiro.png) | `LAB\carlos.fin`: GPO_FINANCEIRO_RESTRICOES aplicada; tentativa de abertura do Painel de Controle bloqueada. |
| [03 — Administrativo](03-wallpaper-administrativo.png) | `LAB\pedro.adm`: GPO_ADMINISTRATIVO_WALLPAPER aplicada e imagem corporativa visível na área de trabalho. |
| [04 — TI](04-ti-sem-restricoes.png) | `LAB\joao.ti`: nenhuma das duas novas GPOs aplicada; Painel de Controle aberto normalmente. |

## Validação funcional

| Conta | Verificações | Aprovadas | Falhas | Evidência |
|---|---:|---:|---:|---|
| joao.ti | 4 | 4 | 0 | [TI](05a-validacao-ti.png) |
| carlos.fin | 4 | 4 | 0 | [Financeiro](05b-validacao-financeiro.png) |
| pedro.adm | 6 | 6 | 0 | [Administrativo](05c-validacao-administrativo.png) |
| **Total** | **14** | **14** | **0** | |

Os testes verificam identidade da sessão, valor NoControlPanel, valor Wallpaper e execução da consulta RSoP. Para o Administrativo, verificam também o estilo Stretch e acesso ao JPEG pelo NETLOGON. As capturas de gpresult identificam a política aplicada a cada perfil e o controlador dc1.lab.test. O comportamento visual complementa a validação do registro.

## Política de senhas do domínio

Consulta registrada em [06-politicas-senhas.png](06-politicas-senhas.png), sem alteração dos parâmetros nesta etapa.

| Parâmetro | Valor observado |
|---|---|
| Complexidade | Ativada |
| Armazenamento em texto claro | Desativado |
| Histórico | 24 senhas |
| Comprimento mínimo | 7 caracteres |
| Idade mínima / máxima | 1 / 42 dias |
| Duração do bloqueio | 30 minutos |
| Limite de tentativas para bloqueio | 0 (bloqueio automático por tentativas desativado) |
| Reinício do contador de bloqueio | 30 minutos |

## Síntese

A aplicação seletiva por OU foi demonstrada nas três sessões. A restrição do Financeiro controla a interface do Windows; não substitui permissões de acesso, privilégios mínimos e demais controles de segurança. A documentação de backups e persistência encontra-se em `manutencao/`.
