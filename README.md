# AllieDiary

Diario quotidiano condiviso di Allegra. App statica HTML/CSS/JavaScript, Supabase Auth + PostgreSQL con Row Level Security, pubblicabile su GitHub Pages.

## File
- `index.html`: interfaccia e logica dell'app.
- `schema.sql`: schema Supabase, autorizzazioni e policy RLS.
- `manifest.webmanifest`, `sw.js`, `icons/`: installazione come web app.
- `allegra.jpg`: foto statica di Allegra già inclusa nella cartella principale; viene mostrata nell’intestazione.

## 1. Crea il progetto Supabase
Crea un progetto Supabase dedicato ad AllieDiary. Non usare il database di GasTrack.

Nel pannello Supabase apri **SQL Editor**, incolla tutto `schema.sql` ed eseguilo.

## 2. Configura l'app
Apri `index.html` e all'inizio dello script sostituisci:

```js
const SUPABASE_URL = "INSERISCI_URL_SUPABASE";
const SUPABASE_ANON_KEY = "INSERISCI_CHIAVE_ANON_O_PUBLISHABLE";
```

con il **Project URL** e la **anon/public key** (o publishable key) mostrati in Supabase > Project Settings > API. Non inserire mai `service_role` o secret key nel browser.

## 3. Crea e autorizza il primo account
1. Pubblica temporaneamente l'app o aprila da un server locale HTTPS/localhost.
2. In AllieDiary scegli **Crea account** e registra email e password.
3. Se Supabase richiede conferma email, conferma l'indirizzo e poi accedi.
4. In Supabase vai in **Authentication > Users**, copia lo User UID.
5. Nel SQL Editor esegui:

```sql
insert into public.alliediary_members (user_id)
values ('INCOLLA-QUI-USER-UID');
```

Da quel momento l'account può accedere al diario. Per ogni altro adulto autorizzato, crea il suo account e ripeti l'inserimento del relativo UID. Non occorrono inviti email. Tutti gli account autorizzati condividono lo stesso archivio.

## 4. Pubblica con GitHub Pages
1. Crea un repository GitHub chiamato `alliediary`.
2. Carica nella root tutti i file e la cartella `icons`.
3. In **Settings > Pages**, scegli deploy da branch `main`, cartella `/ (root)`.
4. Attendi la pubblicazione e apri l'indirizzo GitHub Pages generato.
5. In Supabase > Authentication > URL Configuration, imposta il Site URL con l'indirizzo GitHub Pages e aggiungilo ai Redirect URLs.

## 5. Foto statica di Allegra
La foto di Allegra è già inclusa nella cartella principale come `allegra.jpg`. È un file statico del sito: non viene caricata su Supabase e non è modificabile dall’interfaccia. Le icone iPhone/Android nella cartella `icons` sono state generate dalla stessa fotografia.

## 6. Installazione su iPhone
Apri il sito pubblicato in Safari > Condividi > Aggiungi alla schermata Home. Le icone PNG sono già incluse. Per aggiornamenti futuri, incrementa `CACHE_NAME` in `sw.js` (ad esempio `alliediary-shell-v2`).

## Note sui dati
- Ogni giorno ha una sola scheda con due sezioni aggiornabili separatamente.
- Salvare il mattino non sovrascrive i campi del pomeriggio e viceversa.
- Gli orari vengono salvati come timestamp con fuso orario; la data del diario è quella della giornata di riferimento.
- Sonno notturno e riposo pomeridiano calcolano automaticamente la durata.
- Tutti i campi sono facoltativi, tranne data e ora dell'evacuazione quando si seleziona Sì.
- Le policy RLS limitano ogni lettura/scrittura agli utenti autenticati presenti in `alliediary_members`.
- Il service worker conserva la shell dell'app per un'apertura più rapida; il salvataggio e la lettura dei dati richiedono comunque connessione internet.
