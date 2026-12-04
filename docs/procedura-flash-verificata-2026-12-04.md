# Procedura di flash verificata — Xiaomi BE3600 / RD15

**Data:** 4 dicembre 2026  
**Firmware:** OpenWrt IPQ53xx 32-bit, kernel stock Xiaomi 5.4.213  
**Immagine:** `openwrt-ipq53xx-ipq53xx_32-xiaomi-rd15-qsdk-squashfs-factory.ubi`

## Esito

La procedura è stata applicata con successo a **Xiaomi Salotto (192.168.0.252)**, usando il firmware già funzionante sul dispositivo di riferimento Xiaomi PC.

Il firmware è stato scritto nello slot inattivo, selezionato tramite NVRAM e avviato. Dopo il primo avvio il dispositivo ha ripreso l'indirizzo IP del dispositivo sorgente, **192.168.0.251**. L'utente ha quindi riassegnato manualmente a Xiaomi Salotto l'indirizzo **192.168.0.252** e ha confermato il funzionamento del firmware.

> **Avvertenza critica:** non confondere mai i due router. Xiaomi PC (.251) è il dispositivo di riferimento da non modificare. Xiaomi Salotto (.252) era il target della procedura descritta qui. La mappatura degli slot può essere diversa tra dispositivi: identificare sempre lo slot attivo e quello inattivo dal vivo prima di scrivere.

## Immagine e integrità

Percorso sul Seagate:

`firmware/2026-12-03-arm32-stock-kernel/openwrt-ipq53xx-ipq53xx_32-xiaomi-rd15-qsdk-squashfs-factory.ubi`

- Dimensione: **21.364.736 byte**
- SHA-256: `db06ef6be40e9309f831c919d6f9330a5ba6c6d3380b35b0e7180d1e8d851f5e`

Verificare sempre il file prima del trasferimento:

```bash
sha256sum openwrt-ipq53xx-ipq53xx_32-xiaomi-rd15-qsdk-squashfs-factory.ubi
stat -c '%s' openwrt-ipq53xx-ipq53xx_32-xiaomi-rd15-qsdk-squashfs-factory.ubi
```

## Ambiente e trasporto

- Operazioni lanciate dal **Beelink** tramite il Desktop Commander collegato all'account PersonalePod.
- Collegamento di gestione al router via Ethernet/LAN e SSH.
- Trasferimento dell'immagine via **SCP**.
- **TFTP era stato installato/preparato come precauzione, ma non è stato usato** nella procedura.
- L'archivio di lavoro è il Seagate interno.

Per Xiaomi Salotto, l'accesso SSH usato dal Beelink richiedeva la chiave RSA dedicata e l'abilitazione dell'algoritmo host legacy:

```bash
ssh -i ~/.ssh/xiaomi252_rsa \
  -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=5 \
  -o StrictHostKeyChecking=yes -o HostKeyAlgorithms=+ssh-rsa \
  root@192.168.0.252
```

## Procedura eseguita su Xiaomi Salotto (.252)

### 1. Rilevazione iniziale — sola lettura

Prima della scrittura, il dispositivo risultava avviato da **MTD19 / `rootfs` (slot 0)**:

- `/proc/cmdline` conteneva `ubi.mtd=rootfs`.
- `ubi0` era collegato a MTD19.
- MTD19 e MTD20 avevano entrambi dimensione **44.040.192 byte**.
- MTD20 era lo slot inattivo destinato alla nuova immagine.
- Flag rilevati: `flag_boot_rootfs=0`, `flag_last_success=0`, `flag_boot_success=1`, `flag_try_sys1_failed=0`, `flag_try_sys2_failed=0`.

Questi valori descrivono **quel dispositivo in quella sessione**. Non sono una tabella universale: ripetere i controlli su ogni unità.

### 2. Trasferimento dell'immagine via SCP

Sul router è stato usato il percorso temporaneo:

`/tmp/rd15-openwrt-r1-factory.ubi`

Trasferimento eseguito dal Beelink:

```bash
scp -i ~/.ssh/xiaomi252_rsa \
  -o IdentitiesOnly=yes -o HostKeyAlgorithms=+ssh-rsa \
  /percorso/al/firmware.ubi \
  root@192.168.0.252:/tmp/rd15-openwrt-r1-factory.ubi
```

Sul router è stato verificato lo SHA-256 del file trasferito: corrispondeva al valore atteso sopra riportato.

### 3. Controlli di sicurezza immediatamente prima del flash

Sono stati ricontrollati sul router:

- slot attivo ancora `ubi.mtd=rootfs` / MTD19;
- `flag_boot_rootfs=0` e `flag_last_success=0`;
- MTD20 dimensione 44.040.192 byte;
- `ubi0` collegato a MTD19 e `ubi1` alla partizione di configurazione MTD23.

**Non procedere** se uno di questi controlli non corrisponde alla situazione attesa. Non copiare il numero MTD da un altro esemplare.

### 4. Scrittura UBI sullo slot inattivo

Comando eseguito sulla shell SSH di Xiaomi Salotto:

```sh
ubiformat /dev/mtd20 -f /tmp/rd15-openwrt-r1-factory.ubi -s 2048 -O 2048 -y
sync
```

Risultato registrato: `ubiformat` terminato con **exit code 0** e avanzamento al 100%.

Verifica immediata successiva:
- MTD20 dimensione 44.040.192 byte;
- `ecc_failures=0`;
- `bad_blocks=0`;
- il dispositivo era ancora avviato da MTD19: il nuovo slot non era stato ancora selezionato.

Non è stato ottenuto un dump NAND di read-back byte-per-byte: il tentativo di acquisizione è stato bloccato dal controllo dello strumento. L'esito positivo di `ubiformat`, insieme ai controlli MTD e al successivo avvio operativo, è la verifica disponibile; non va descritta come verifica binaria completa.

### 5. Selezione dello slot e riavvio

Dopo il flash, nella shell SSH **del router target**, sono stati eseguiti i seguenti comandi NVRAM:

```sh
nvram set flag_boot_rootfs=1
nvram set flag_last_success=1
nvram set flag_boot_success=1
nvram set flag_try_sys1_failed=0
nvram set flag_try_sys2_failed=0
nvram set flag_ota_reboot=0
nvram commit
sync
reboot
```

Questa selezione corrispondeva al caso specifico di Xiaomi Salotto: il firmware nuovo era stato scritto in MTD20 / slot 1. **Non usare questi valori alla cieca su un altro router.** Accertare sempre quale slot contiene il firmware nuovo e come il bootloader interpreta i flag.

### 6. Primo avvio e indirizzo IP

Al primo avvio la rete Wi-Fi OpenWrt è comparsa. Il router ha però ereditato dall'immagine/configurazione sorgente l'indirizzo LAN **192.168.0.251**.

Questo ha creato un potenziale conflitto con Xiaomi PC, che usa già .251. La gestione è stata risolta collegandosi alla rete OpenWrt e riassegnando a Xiaomi Salotto l'indirizzo **192.168.0.252**.

Per ogni nuova installazione:
1. isolare il dispositivo sorgente se condivide la stessa LAN;
2. individuare l'indirizzo effettivo del router appena avviato (gateway DHCP / ARP);
3. assegnare un IP univoco prima di ricollegare gli altri dispositivi;
4. verificare nuovamente accesso web e SSH.

## Differenza tra Xiaomi PC (.251) e Xiaomi Salotto (.252)

| Dispositivo | Ruolo | Stato slot noto |
|---|---|---|
| Xiaomi PC — .251 | riferimento funzionante, non toccare | nella procedura precedente: stock su MTD19/slot 0 e OpenWrt custom su MTD20/slot 1 |
| Xiaomi Salotto — .252 | target flash del 4 dicembre | prima del flash: OpenWrt precedente su MTD19/slot 0; stock su MTD20/slot 1; dopo la scrittura, OpenWrt nuovo su MTD20 |

La sequenza di scrittura su .252 è stata quindi effettuata sullo slot inattivo MTD20, mantenendo intatto il sistema in esecuzione su MTD19 fino alla selezione del nuovo slot.

## Checklist per ripetere la procedura su un terzo esemplare

- [ ] Identificare fisicamente e logicamente il router target; annotare IP e MAC.
- [ ] Fare inventario live di `/proc/cmdline`, `/proc/mtd`, UBI e flag NVRAM.
- [ ] Identificare lo slot attivo e lo slot inattivo: non assumere MTD19/MTD20.
- [ ] Verificare dimensione della partizione target e compatibilità dell'immagine.
- [ ] Verificare SHA-256 e dimensione dell'immagine sul Beelink.
- [ ] Trasferire via SCP e verificare di nuovo SHA-256 sul router.
- [ ] Ricontrollare tutti i guard immediatamente prima di `ubiformat`.
- [ ] Eseguire `ubiformat` solo sulla partizione inattiva correttamente identificata.
- [ ] Verificare exit code, dimensione MTD, errori ECC e bad blocks.
- [ ] Impostare i flag NVRAM coerenti con lo slot realmente scritto; commit e sync.
- [ ] Riavviare e verificare live la cmdline, UBI, kernel, SSH e LuCI.
- [ ] Correggere l'IP LAN prima di ricollegare il dispositivo sorgente.
- [ ] Conservare backup e log; non dichiarare completata la procedura finché il nuovo firmware non è stato avviato e verificato.

## Limiti della verifica registrata

- Confermati: trasferimento SCP, SHA-256 sorgente/router coincidente, `ubiformat` exit 0, MTD senza bad blocks/ECC failures, avvio della rete Wi-Fi OpenWrt e successiva correzione IP da parte dell'utente.
- Non acquisito: dump NAND post-scrittura byte-per-byte.
- Da eseguire/registrare in un collaudo completo: acquisizione post-boot di `/proc/cmdline`, `uname -a`, flag NVRAM, `ubinfo -a`, test SSH, LuCI e test funzionali radio/rete.

---
Documento redatto sulla base dei comandi e dei risultati registrati nella sessione del 4 dicembre 2026. Dove un controllo non è stato acquisito, è esplicitamente indicato come non verificato.
