
# Removendo Recursos da Google Cloud

**Competências da Aula**

- Remover instâncias e discos via Cloud Shell;
- Remover infraestrutura de rede (Firewall, NAT, Router e VPC).

### LAB 14.1 - Remover Instâncias e Discos na GCP

Neste **laboratório**, vamos aprender como remover os recursos de computação. **Atenção:** Discos extras criados manualmente não são deletados automaticamente com a VM, por isso precisam de um comando dedicado.

1. Para começar, logue em sua conta na GCP.

![Acessar a instância na GCP - ETAPA 1](images/login-gcp1.png)

2. Abra o **Cloud Shell**.

![Acessar a instância na GCP - ETAPA 2](images/login-gcp2.png)

> Se você ficou muito tempo sem acessar o Cloud Shell, clique no link **Autorizar**.

3. Maximize o terminal do Cloud Shell.

![Acessar a instância na GCP - ETAPA 3](images/login-gcp3.png)


4. Para remover as instâncias, execute o seguinte comando:

```bash
gcloud compute instances delete \
  sysadmin-ops-server sysadmin-app-server \
  --zone=us-central1-c --quiet
```

5. Para remover discos de dados:

```bash
gcloud compute disks delete \
 disk-703-backup disk-703-luks \
 --zone=us-central1-c --quiet
```

### LAB 14.2 - Remover Componentes de Rede

Neste **laboratório**, vamos aprender como remover os recursos de computação. A remoção da rede VPC é um processo em cascata. O GCP impede a exclusão de um recurso "pai" se ele ainda possuir recursos "filhos" ativos.

1. Primeiro, precisamos remover regras de Firewall:

```bash
gcloud compute firewall-rules delete \
    vpc-sysadmin-allow-http \
    vpc-sysadmin-allow-https \
    vpc-sysadmin-allow-ssh \
    vpc-sysadmin-allow-icmp \
    allow-app703-internal \
    --quiet
```

2. Em seguida, remova o Cloud NAT:

```bash
gcloud compute routers nats delete nat-sysadmin \
    --router=router-sysadmin \
    --region=us-central1 \
    --quiet
```
> O NAT é um serviço dependente do roteador.

3. Remova o Cloud Router:

```bash
gcloud compute routers delete router-sysadmin \
    --region=us-central1 \
    --quiet
```

4. Para finalizar, remova a rede VPC:

```bash
gcloud compute networks delete vpc-sysadmin --quiet
```

#### Notas Importantes

* **Hierarquia de Dependência:** Se o comando de deletar a rede (`networks delete`) falhar, leia o erro. Ele indicará exatamente qual recurso (geralmente uma regra de Firewall ou uma VM esquecida) ainda está "usando" a rede.
* **Ordem Crítica:** 1. Instâncias e Discos -> 2. Firewall -> 3. NAT -> 4. Router -> 5. VPC.
* **A flag `--quiet` ou `-q`:** Essencial para automação, pois assume "Sim" para todos os prompts de exclusão, evitando que o script pare aguardando interação humana.
* **Rede no modo Automático vs. Customizado:** Em redes de modo automático, o GCP remove as sub-redes automaticamente ao deletar a VPC. Em redes customizadas, pode ser necessário remover sub-redes específicas antes da VPC se houver recursos vinculados a elas.
* **IPs Estáticos:** Caso tenha reservado IPs estáticos externos, lembre-se de liberá-los para evitar cobranças residuais:
    `gcloud compute addresses delete [NOME_DO_IP] --region=us-central1 --quiet`
