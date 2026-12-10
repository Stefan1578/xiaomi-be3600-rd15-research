# Xiaomi BE3600 RD15 — guida di installazione e primo accesso SSH

**Stato:** procedura di accesso stock ricostruita dalle sessioni del progetto; il firmware dual-mode resta un candidato non validato su hardware.

## 1. Prima di iniziare

- Collegare un computer alla rete LAN del router.
- Individuare l'indirizzo IP effettivo del router. Negli esempi si usa `192.168.0.251`; sostituirlo con l'indirizzo reale (per esempio `192.168.0.252`).
- Sul computer devono essere disponibili Python 3 e OpenSSH.
- Serve lo script di terze parti `source/scripts/rd15_ssh.py`, proveniente dal pacchetto/repository identificato nelle sessioni come `ZeroHzzzz-v0.2.0`.
- Lo script non è incluso nel firmware dual-mode. Il percorso locale usato durante le sessioni era `firmware-esterni/ZeroHzzzz-v0.2.0/source/scripts/rd15_ssh.py`. L'URL upstream e la licenza non sono stati conservati/verificati: prima di redistribuire lo script o automatizzarne il download, identificarne la fonte originale e verificarne la licenza.

Impostare nel terminale il percorso effettivo dello script:

```bash
SCRIPT="/percorso/ZeroHzzzz-v0.2.0/source/scripts/rd15_ssh.py"
ROUTER_IP="192.168.0.251"
```

## 2. Recuperare la password root

Eseguire prima il comando `password`:

```bash
python3 "$SCRIPT" password --ip "$ROUTER_IP"
```

Lo script calcola/mostra la password root iniziale prevista dalla procedura. Conservare la password in modo sicuro e non inserirla in documentazione, ticket o repository pubblici.

## 3. Abilitare SSH sul firmware stock

Solo dopo aver recuperato la password, eseguire:

```bash
python3 "$SCRIPT" unlock --ip "$ROUTER_IP" --yes
```

Nelle sessioni del progetto, `unlock` avviava il servizio Dropbear sul firmware stock. L'operazione non equivale allo sblocco del bootloader.

**Non eseguire automaticamente il sottocomando `persist`.** Non faceva parte della procedura effettivamente utilizzata e abilita un comportamento persistente che richiede una valutazione separata.

## 4. Collegarsi via SSH

Per router che presentano una chiave host RSA legacy, usare:

```bash
ssh -o HostKeyAlgorithms=+ssh-rsa \
    -o PreferredAuthentications=password \
    -o PubkeyAuthentication=no \
    root@"$ROUTER_IP"
```

Quando richiesto, inserire la password ottenuta al punto 2. L'opzione `HostKeyAlgorithms=+ssh-rsa` abilita la compatibilità con la chiave host legacy; le altre due opzioni forzano l'autenticazione tramite password, come nella procedura usata sul Beelink.

Se il client segnala ancora un problema relativo a RSA, non allargare indiscriminatamente gli algoritmi: verificare prima il messaggio esatto e la versione di OpenSSH.

## 5. Verifica dell'accesso

Dopo l'accesso, verificare l'identità e la versione del sistema senza modificare la configurazione:

```sh
id
uname -a
cat /etc/os-release 2>/dev/null
```

L'accesso SSH consente di amministrare il sistema, ma non implica che il bootloader sia sbloccato né che sia sicuro scrivere sulle partizioni.

## 6. Limiti e avvertenze

- I comandi sopra descrivono l'accesso al **firmware stock Xiaomi** tramite lo script esterno, non l'accesso al firmware OpenWrt già installato.
- L'indirizzo IP è un esempio: usare quello assegnato alla propria unità.
- La password è specifica dell'unità/procedura; non esiste una password universale da copiare da questa guida.
- L'abilitazione Dropbear ottenuta con `unlock` non va descritta come permanente.
- Non eseguire comandi di flash, erase, partizionamento o aggiornamento durante la sola fase di accesso SSH.
- La procedura è stata ricostruita dalle sessioni sul dispositivo del progetto; prima di pubblicarla come istruzione universale per tutte le revisioni RD15, serve una verifica indipendente su un'unità di test.
- Il firmware dual-mode incluso nel pacchetto è ancora un candidato: non è stato avviato o collaudato su hardware e non è approvato per installazioni su router di produzione.

## 7. Scelta dell'immagine firmware

Il pacchetto contiene due formati distinti:
- `firmware/rd15-dual-mode-factory.ubi`
- `firmware/rd15-dual-mode-sysupgrade.bin`

Questa guida **non autorizza a caricare uno dei due file dalla GUI stock Xiaomi**. La compatibilità della GUI stock e la procedura di scrittura corretta non sono state verificate. Non procedere al flash finché non è stata definita e testata una procedura specifica con recupero/rollback disponibile.
