# Tab strip in stile Chrome per Firefox Android

Questa cartella contiene delle **patch** per il sorgente ufficiale di Firefox per Android (Fenix) che rendono la
barra delle schede (tab strip) uguale, nel comportamento, a quella di **Chrome per Android**, e la fa
**comparire e sparire in tempo reale** quando si apre o si chiude un pieghevole come il **Samsung Galaxy Z Fold**.
Allo stesso modo i siti passano **al volo** dalla versione desktop (telefono aperto) a quella mobile (telefono chiuso).

Le patch sono pensate per essere **riapplicate a ogni aggiornamento di Firefox**: quasi tutto il codice sta in file
nuovi e le modifiche ai file esistenti sono poche righe, così i conflitti con le nuove versioni di Firefox sono rari
e, quando capitano, facili da risolvere. Le funzioni aggiuntive hanno ognuna la propria patch **facoltativa**: se un
aggiornamento di Firefox ne rompe una, la nuova versione esce lo stesso senza quella funzione, e te lo dice (vedi
«Patch obbligatorie e facoltative»). Le funzioni in programma sono descritte in [`PIANO.md`](PIANO.md).

> ⚠️ Il codice di Firefox per Android non vive più in questo repository (archiviato nel 2024, fermo a Firefox 125),
> ma in [`mozilla-firefox/firefox`](https://github.com/mozilla-firefox/firefox) sotto `mobile/android/`. La patch va
> quindi applicata a quel repository; gli script qui sotto lo scaricano per te.

## Senza PC: APK pronti da scaricare dal telefono

Non serve un computer: GitHub compila l'APK da solo e lo pubblica nelle
[**Release**](https://github.com/Waph1/firefox-android-tab_strip/releases) di questo repository. Ogni giorno
controlla se è uscita una nuova versione stabile di Firefox per Android e, se sì, pubblica la nuova versione con la
patch (la compilazione richiede circa un'ora).

**Configurazione (una volta sola, dal browser del telefono):** gli APK devono essere firmati sempre con la stessa
chiave, altrimenti gli aggiornamenti non si installano. La chiave viene generata da GitHub alla prima compilazione e
salvata nel repository **cifrata**; per cifrarla e decifrarla serve una password che conosce solo GitHub:

1. apri <https://github.com/Waph1/firefox-android-tab_strip/settings/secrets/actions/new> (se sul telefono non si
   apre, usa «Visualizza sito desktop» nel browser);
2. **Name:** `APK_SIGNING_PASSWORD`;
3. **Secret:** una password lunga e casuale, **almeno 20 caratteri** (ad es. quella suggerita dal gestore di password
   del telefono). Non devi ricordarla, ma non cancellare né cambiare il secret: senza quella password la chiave non
   è più utilizzabile e per aggiornare bisognerebbe disinstallare l'app;
4. **Add secret**.

Dal giorno dopo (o subito: **Actions → Chrome-like tab strip → Run workflow → Run workflow**) compare la prima
Release. Per installarla dal telefono: apri la Release, scarica il file `.apk`, aprilo e consenti l'installazione.
L'app usa il pacchetto dedicato `org.mozilla.firefox.tabstrip`, quindi **convive con il Firefox del Play Store**
(non serve disinstallarlo). Gli aggiornamenti successivi si installano **dall'app stessa** (vedi «Aggiornamenti
dall'app»).

- **Migrazione una tantum dalle build precedenti del fork** (`org.mozilla.firefox`): sincronizza prima i dati con
  il tuo account Mozilla, installa il nuovo APK a fianco e poi disinstalla la vecchia versione.
- **Passkey e gestori di password (es. Bitwarden)**: alla prima creazione o utilizzo di una passkey, Bitwarden
  chiederà una sola volta di autorizzare `org.mozilla.firefox.tabstrip` come browser/app privilegiata attendibile.

Se una nuova versione di Firefox cambia il codice toccato da una patch, GitHub ti manda un'e-mail: la patch va
aggiornata (vedi «Quando esce una nuova versione di Firefox»). Se è una patch obbligatoria la compilazione fallisce e
resta disponibile l'ultima Release funzionante; se è facoltativa la nuova Release esce lo stesso, senza quella
funzione, e l'app te lo dice prima di aggiornare.

## Cosa cambia

### Comparsa automatica, come in Chrome (pieghevoli, tablet, split-screen, Samsung DeX)

| Situazione                                            | Tab strip |
|-------------------------------------------------------|-----------|
| Z Fold **aperto** (schermo interno)                   | ✅ visibile |
| Z Fold **chiuso** (schermo esterno)                   | ❌ nascosta, toolbar da telefono |
| Tablet o Samsung **DeX** (finestra > 600dp × > 480dp) | ✅ visibile |
| Split-screen o finestra ridimensionata (≤ 600dp × 480dp) | ❌ nascosta, passa al volo alla UI mobile |
| Telefono in verticale o in orizzontale (es. video a schermo intero) | ❌ nascosta |

La regola segue **le dimensioni effettive della finestra** dell'app (larghezza > 600dp e altezza > 480dp, le stesse
soglie usate dalla toolbar di Firefox): funziona allo stesso modo aprendo/chiudendo un pieghevole, ridimensionando una
finestra su **Samsung DeX** o attivando lo **split-screen** (con un'altra app o con una seconda finestra di Firefox). Non
dipende dal fatto che il dispositivo fisico sia un tablet: fuori dal multi-finestra / DeX è comunque richiesto almeno un
lato minimo da tablet (`smallestScreenWidthDp ≥ 600dp`), così un telefono ruotato in orizzontale (ad esempio mettendo un
video a schermo intero) non scatta mai nella modalità desktop.

Quando si apre o si chiude il telefono, o si ridimensiona la finestra:

- con la **barra degli indirizzi in alto**, la tab strip appare/scompare **al volo**, con un'animazione, e tutto il
  resto si adatta subito: altezza della toolbar e dell'area della pagina, pulsanti della toolbar
  (avanti/indietro/ricarica sugli schermi larghi);
- con la **barra degli indirizzi in basso** o con la **tab strip in basso** (da Firefox 158 la posizione di entrambe
  si sceglie in **Impostazioni → Personalizza**), Firefox ricostruisce la schermata (si riavvia l'activity, le
  schede restano dove sono), esattamente come fa Chrome quando cambia formato tra telefono e tablet. La barra
  degli indirizzi resta dove l'hai messa; la tab strip compare in alto o in basso secondo la preferenza.

Upstream, invece, Firefox **disabilita** la tab strip sui pieghevoli (controllo della cerniera in
`Settings.isTabStripEligible`) e decide una sola volta all'avvio.

### Siti in versione desktop o mobile, seguendo la finestra

Come per la tab strip, con le impostazioni predefinite Firefox mostra i siti nella **versione desktop** nelle finestre
grandi e nella **versione mobile** in quelle piccole, e passa dall'una all'altra **al volo** anche ridimensionando la
finestra in split-screen o su Samsung DeX:

| Situazione                                                                     | Siti                |
|--------------------------------------------------------------------------------|---------------------|
| Z Fold **aperto**, tablet, finestra DeX larga (> 600dp × > 480dp)              | 🖥️ versione desktop |
| Z Fold **chiuso**, telefono (anche in orizzontale), split-screen o DeX ridotta | 📱 versione mobile  |

- La scheda che stai guardando si **ricarica subito** nella nuova versione (passando, ad es., da `m.sito.com` a
  `sito.com` quando torna desktop); le altre schede si ricaricano quando le selezioni, così aprire o chiudere il
  telefono non ricarica decine di pagine tutte insieme.
- Finché un **video HTML5 è a schermo intero** (es. YouTube in fullscreen, anche da split-screen o DeX), i cambi di
  orientamento o dimensione della finestra non cambiano modalità né ricaricano la pagina, così la riproduzione non
  viene interrotta.
- **Impostazioni → Impostazioni dei siti web → Richiedi sempre sito desktop** viene ricordata **separatamente per lo
  schermo grande e per quello piccolo**: l'interruttore mostra e modifica il valore dello schermo che stai usando. Per
  avere i siti desktop anche a telefono chiuso, ad esempio, basta attivarlo dallo schermo esterno. Predefinito: attivo
  sullo schermo grande, disattivo su quello piccolo (come upstream). Cambiarlo aggiorna anche le schede già aperte.
- Se per una scheda scegli dal menu **Sito desktop** la versione opposta a quella predefinita, quella scheda la
  **mantiene** anche aprendo e chiudendo il telefono (e dopo un riavvio di Firefox); se dal menu rimetti la versione
  predefinita, la scheda torna a seguire lo schermo.

Upstream, invece, Firefox sceglie la versione predefinita una sola volta, in base allo schermo su cui si avvia, e le
schede aperte restano nella versione con cui sono state aperte.

### Aspetto e comportamento delle schede, come in Chrome

- **Scheda "folio"**: la scheda selezionata ha gli angoli superiori arrotondati e i "piedini" concavi in basso
  che la fondono con la toolbar sottostante; le altre schede sono trasparenti e separate da **divisori verticali**
  (nascosti accanto alla scheda selezionata).
- **Larghezza dinamica**: le schede si dividono lo spazio disponibile tra **108dp e 265dp**; sotto il minimo la
  strip scorre orizzontalmente. Le variazioni di larghezza sono animate (150 ms).
- **Pulsante di chiusura**: sempre visibile sulla scheda selezionata, nascosto sulle altre quando sono più strette
  di 156dp.
- **Chiusura rapida di più schede**: dopo aver chiuso una scheda le altre mantengono la larghezza per 1,5 secondi,
  così la ✕ della scheda successiva finisce sotto il dito (come Chrome); poi si ridimensionano.
- **Animazioni**: le nuove schede salgono dal basso nella strip, quelle chiuse scendono e svaniscono (150 ms).
- **Pulsante "+"** subito dopo l'ultima scheda, che resta agganciato al bordo quando le schede non ci stanno.
- **Indicatore di caricamento** al posto della favicon mentre la pagina carica.
- **Pulsante navigazione privata** in fondo alla strip (come il selettore "Incognito" di Chrome) quando esistono
  schede dell'altra modalità: un tocco passa all'ultima scheda usata dell'altra modalità.
- **Titoli sfumati** alla fine invece che troncati, altezza della strip di **40dp** come in Chrome.
- **Menu della scheda**: tenendo premuta una scheda si apre il suo menu, come in Chrome: **Aggiorna**, **Chiudi
  scheda**, **Chiudi le altre schede** (quelle normali o private, come la scheda; compare il messaggio con
  **Annulla**) e le voci delle funzioni facoltative. Se invece la scheda viene trascinata, il menu si chiude e la
  scheda si sposta.
- Restano: trascinamento con pressione prolungata per riordinare, scroll automatico alla scheda selezionata/nuova,
  accessibilità (azione "Chiudi scheda" per TalkBack).

Colori e icone restano quelli di Firefox (tema chiaro/scuro/privato e sfondi della home compresi).

La preferenza **Impostazioni → Personalizza → Tab strip** continua a funzionare: se attiva (predefinito), la strip
compare automaticamente quando c'è spazio; se disattivata non compare mai. Quando è attiva si può scegliere anche la
**posizione della tab strip** (in alto o in basso), pure dallo schermo esterno.

### Aggiornamenti dall'app

Gli APK pubblicati nelle Release si aggiornano da soli, come le app installate fuori dal Play Store:

- una volta al giorno, all'apertura, Firefox legge il file `update.json` dell'ultima Release di questo repository;
- se c'è una versione più recente, firmata con la stessa chiave, chiede **«Aggiornamento disponibile… Vuoi
  aggiornare ora?»**: con **Aggiorna** scarica l'APK (con la barra di avanzamento) e apre l'installazione di Android,
  che chiede l'ultima conferma; con **Più tardi** lo richiede il giorno dopo;
- per controllare subito, senza aspettare il giorno dopo: **Impostazioni → Informazioni su Firefox → Cerca
  aggiornamenti** (dice anche se Firefox è già aggiornato o se questa versione non si aggiorna da GitHub);
- la prima volta Android chiede di **consentire a Firefox di installare app** (Impostazioni → Installa app
  sconosciute): basta attivare l'interruttore e tornare indietro;
- se nella nuova versione **mancano funzioni facoltative** (la loro patch non si applica ancora alla nuova versione
  di Firefox), la finestra lo dice: in evidenza quelle che hai nella versione installata e che perderesti
  aggiornando, poi le altre. Così decidi subito se aggiornare o aspettare la versione corretta; con **Salta questa
  versione** il controllo giornaliero non la propone più (te la mostra solo «Cerca aggiornamenti») e propone la
  prossima, anche la stessa versione di Firefox ricompilata con la patch sistemata, che ripristina le funzioni
  («Questa versione ripristina: …»);
- **Impostazioni → Informazioni su Firefox → Funzioni della patch** elenca le funzioni facoltative incluse nella
  versione installata e quelle mancanti (con ⚠️ se ne manca qualcuna). La voce compare quando esiste almeno una
  funzione facoltativa.

Le build compilate sul computer (firmate con un'altra chiave) e le varianti `nightly`/`debug` non propongono mai
aggiornamenti. Chi usa un fork con le proprie Release deve cambiare `UPDATE_INFO_URL` in `SelfUpdater.kt`.

### Funzioni facoltative

Ognuna ha la propria patch (vedi «Patch obbligatorie e facoltative»); le funzioni incluse nella versione installata
sono elencate in **Impostazioni → Informazioni su Firefox → Funzioni della patch**.

- **Nuova scheda con la barra degli indirizzi attiva** (`0010`): il pulsante **"+"** della tab strip, dalle pagine
  e dalla home, apre la nuova scheda con la barra degli indirizzi **già selezionata**, pronta per scrivere un
  indirizzo o una ricerca (con la tastiera a schermo, se non c'è una tastiera fisica). La scheda nuova è privata se
  la tab strip mostra le schede private. Upstream la barra viene selezionata solo con alcune impostazioni della home
  (ad es. non quando la home è mostrata in una scheda propria).
- **Scorciatoie da tastiera fisica** (`0020`), come in Chrome e in Firefox per computer. Firefox le riceve **prima
  della pagina**, così funzionano anche mentre si scrive in un sito; l'elenco compare anche nella schermata delle
  scorciatoie di Android (**Meta+/**).

  | Tasti                               | Azione                                                                  |
  |-------------------------------------|-------------------------------------------------------------------------|
  | Ctrl+T                              | nuova scheda (con la barra attiva, se c'è anche la funzione `0010`)     |
  | Ctrl+W, Ctrl+F4                     | chiude la scheda; sull'ultima torna alla home                           |
  | Ctrl+Shift+T                        | riapre l'ultima scheda chiusa                                           |
  | Ctrl+Tab / Ctrl+Shift+Tab           | scheda successiva / precedente, in giro (tenendo premuto continua)      |
  | Ctrl+PagGiù / Ctrl+PagSu            | come Ctrl+Tab / Ctrl+Shift+Tab                                          |
  | Ctrl+1 … Ctrl+8, Ctrl+9             | va alla scheda N; Ctrl+9 all'ultima                                     |
  | Ctrl+L, Alt+D, F6                   | seleziona la barra degli indirizzi                                      |
  | Ctrl+R, F5                          | aggiorna la pagina                                                      |
  | Ctrl+Shift+R, Ctrl+F5               | aggiorna ignorando la cache                                             |
  | Alt+← / Alt+→                       | indietro / avanti                                                       |
  | Ctrl+F                              | trova nella pagina                                                      |
  | Ctrl+D                              | aggiunge la pagina ai segnalibri                                        |
  | Alt (premuto e rilasciato da solo), F10 | apre il menu                                                        |
  | Ctrl+Q                              | chiude Firefox **senza conferma**: le schede restano per la prossima apertura |

  Ctrl+T e Ctrl+Q funzionano ovunque, le altre sulle pagine e sulla home (non, ad es., nelle impostazioni). Ctrl+Shift+T
  riapre subito le schede appena chiuse (anche private, come «Annulla»), poi l'ultima delle schede chiuse di recente
  (solo normali). Ctrl+Tab e Ctrl+1 … Ctrl+9 saltano le schede nascoste nella tab strip (ad es. quelle dei gruppi
  chiusi, funzione `0080`). AltGr (usato per scrivere caratteri come @ o [) e il tasto Meta non attivano scorciatoie.
  Limite: i siti che usano le stesse combinazioni (ad es. Ctrl+F in un editor online) non le ricevono.
- **Menu a tendina sugli schermi grandi** (`0030`): a schermo grande il menu **⋮** delle pagine e della home scende
  dal pulsante, in alto a destra, come in Chrome per tablet, invece di salire dal basso; con la barra degli indirizzi
  in basso si apre verso l'alto. Il contenuto è quello di Firefox (sottomenu compresi), cambia solo la finestra: se è
  più alto dello schermo scorre, si chiude toccando fuori, con Indietro/Esc o ripremendo F10 o il tasto Menu. A
  schermo piccolo, e per le schede aperte da altre app, resta il pannello dal basso. La tendina si posiziona in base
  all'altezza di tab strip e barra degli indirizzi; se si apre o si chiude il telefono con il menu aperto, resta
  com'è fino alla chiusura.
- **Zoom delle pagine come su computer** (`0040`), **solo a schermo grande**: la pagina si ingrandisce e si
  riorganizza come con lo zoom di Firefox per computer (livelli 30–300%).
  - **Zoom predefinito** in Impostazioni → Personalizza → «Zoom delle pagine (schermo grande)», dove si può anche
    azzerare lo zoom di tutti i siti.
  - **Zoom per sito**, ricordato per ogni sito; nelle schede private vale solo finché restano aperte.
  - Si cambia dal menu ⋮, con la riga **Zoom − 110% +** (toccando la percentuale si torna allo zoom predefinito), o
    con **Ctrl + / Ctrl − / Ctrl 0** (elencate anche nella schermata delle scorciatoie **Meta+/**), che mostrano per un attimo il nuovo zoom.
  - Chiudendo il telefono le pagine tornano al 100%; riaprendolo torna lo zoom scelto, al volo.

  GeckoView non offre lo zoom delle pagine di Firefox per computer: lo applica un'estensione interna e invisibile
  (la proprietà CSS `zoom`), quindi il PDF, la modalità lettura e le pagine interne di Firefox non si ingrandiscono, e
  su qualche sito particolare (editor, mappe) possono esserci piccoli difetti: basta rimettere quel sito al 100%.
- **Barra dei segnalibri** (`0050`), **solo a schermo grande**: una riga accanto alla barra degli indirizzi (sotto
  se la barra è in alto, sopra se è in basso), sulle pagine e nella home, con i segnalibri della cartella **«Barra
  dei segnalibri»**, quella della barra dei segnalibri di Firefox per computer: con Sync è la stessa del PC.
  - Ogni segnalibro mostra l'icona del sito e il titolo; le cartelle si aprono a tendina (le sottocartelle di
    fianco), i separatori sono righe verticali e i segnalibri che non ci stanno finiscono nel pulsante **»**.
  - Tocco o clic: apre il segnalibro nella scheda corrente (dalla home, come i segnalibri della home); **Ctrl+clic**
    o **clic centrale**: in una nuova scheda in background.
  - **Pressione prolungata** o **clic destro** su un segnalibro della barra: Apri in nuova scheda, Apri in scheda
    privata, Modifica (l'editor dei segnalibri di Firefox, dove si può anche cambiare cartella), Elimina.
  - Scorrendo la pagina si nasconde insieme alla barra degli indirizzi; rilegge i segnalibri quando compare e dopo
    ogni sincronizzazione. Se la cartella è vuota, la barra spiega come riempirla.
  - Si mostra e si nasconde in Impostazioni → Personalizza → «Barra dei segnalibri (schermo grande)» o con
    **Ctrl+Shift+B**, che cambia la stessa impostazione.
  - Ctrl+D e la stellina salvano i segnalibri in «Segnalibri mobile», come sempre: per metterli nella barra,
    Modifica → cartella «Barra dei segnalibri».
- **Mouse e trackpad** (`0060`) sulla tab strip, come in Chrome:
  - **clic centrale** su una scheda: la chiude;
  - **clic destro** su una scheda: apre il suo menu (lo stesso della pressione prolungata), senza selezionarla;
  - **rotella** (anche quella verticale) o scorrimento del trackpad: fa scorrere le schede;
  - tenendo il mouse fermo su una scheda compare un **suggerimento** con il titolo completo e il sito.

  Le schede e il pulsante di chiusura si evidenziano già sotto il mouse in Firefox. Per la barra dei segnalibri
  (clic centrale, Ctrl+clic, clic destro) vedi la funzione `0050`.
- **Icona audio sulle schede** (`0070`), come in Chrome: una scheda che sta riproducendo audio mostra un
  **altoparlante** dopo il titolo, una scheda silenziata un altoparlante barrato. Toccare l'icona silenzia o riattiva
  l'audio della scheda, come la voce «Disattiva audio della scheda» / «Riattiva audio della scheda» del menu della
  scheda. Sulle schede strette si accorcia prima il titolo. L'icona segue gli elementi audio e video della pagina: i
  suoni di qualche gioco che non li usa non la mostrano.
- **Gruppi di schede nella tab strip** (`0080`): i gruppi di schede di Firefox (quelli della panoramica delle schede)
  compaiono nella tab strip come in Chrome. Sono **attivi** (si possono disattivare in Impostazioni → Schede → Gruppi
  di schede).
  - Prima delle schede di un gruppo c'è un'**etichetta** del colore del gruppo con il suo nome (un pallino colorato
    se non ha nome); le schede del gruppo sono sottolineate con il suo colore e stanno **sempre vicine**.
  - Toccando l'etichetta il gruppo **si chiude o si riapre** (chiuso, mostra quante schede ha). Se contiene la scheda
    attiva, si passa alla scheda più vicina fuori dal gruppo (se non ce ne sono, il gruppo resta aperto); un gruppo
    chiuso si riapre da solo quando una sua scheda viene selezionata, ad es. dalla panoramica delle schede.
  - Menu della scheda: **Aggiungi la scheda a un gruppo** (la scelta del gruppo di Firefox, dove si può anche crearne
    uno nuovo) e **Rimuovi dal gruppo**.
  - Pressione prolungata o clic destro sull'etichetta: **Modifica il gruppo** (nome e colore, con la schermata di
    Firefox), **Separa il gruppo** (le schede restano), **Chiudi il gruppo**, che lo chiude come la panoramica delle
    schede: sparisce dalla tab strip e si riapre da lì.
  - I gruppi creati nella panoramica delle schede compaiono nella tab strip e viceversa. Le schede private non hanno
    gruppi, come in Firefox.
- **Segnalazioni dei crash su GitHub** (`0090`): le segnalazioni dei crash non vanno più a Mozilla (che non corregge
  i crash di un Firefox modificato) ma a questo repository, per poterli correggere.
  - Dopo un crash Firefox chiede, come sempre, se inviare la segnalazione (la finestra ora dice «a GitHub»).
    Inviandola compare una **notifica** «Segnalazione del crash pronta»: toccandola si apre in Firefox una **nuova
    issue già compilata** (tipo di crash, versione, funzioni della patch incluse e mancanti, telefono, ultime azioni
    dell'app e lo stack dell'errore). Si controlla e si invia con «Submit new issue»: serve essere collegati a GitHub.
  - L'app non contiene chiavi di GitHub e non invia nulla da sola. La stessa issue si riapre dall'elenco dei crash
    (scrivendo `about:crashes` nella barra degli indirizzi), anche se le notifiche di Firefox sono disattivate.
  - Per i crash del motore Gecko (codice nativo) la issue dice solo in quale processo è avvenuto: il minidump resta
    sul telefono. Sono quasi sempre problemi di Mozilla, non della patch.
- **Indirizzi senza «www.»** (`0100`): se un indirizzo scritto senza «www.» (ad es. `sito.it`) non si apre perché
  il sito risponde solo con «www.» davanti (il dominio senza «www.» non esiste, non risponde o ha un certificato
  valido solo per `www.sito.it`), Firefox apre da solo `www.sito.it`. La pagina di errore compare per un attimo e
  poi viene sostituita, anche nella cronologia della scheda (Indietro non ci torna).
  - Vale per gli indirizzi aperti da Firefox: scritti nella barra degli indirizzi, segnalibri, cronologia, link
    aperti da altre app. I link dentro le pagine restano come sono.
  - Prima di riprovare Firefox controlla che `www.sito.it` esista: per un sito che non esiste resta l'errore
    originale. Non riprova per i sottodomini (ad es. `negozio.sito.it`), gli indirizzi IP o con una porta, né una
    seconda volta se fallisce anche l'indirizzo con «www.». Per riservatezza, non usa il DNS di sistema nelle schede
    private né quando DNS-over-HTTPS è impostato su protezione massima.
- **Popup delle estensioni nella barra** (`0110`): rende accessibili e comode le estensioni con finestrella popup
  (come Bitwarden).
  - Nelle finestre larghe (`> 600dp`), aggiunge nella barra degli indirizzi il pulsante puzzle **Estensioni** con il menu
    rapido di tutte le estensioni installate (e i relativi badge); puoi **fissare** le preferite direttamente nella
    barra (con supporto al badge numerico live) e rimuoverle con pressione prolungata.
  - Il popup dell'estensione si apre in una **finestra flottante** ben proporzionata vicino alla barra (invece di
    coprire l'intero schermo). Toccando fuori, usando Indietro o il pulsante di riduzione, la finestra si **minimizza**
    mantenendo viva la sessione dell'estensione in memoria.
  - Dal menu dei 3 puntini **⋮** (su qualsiasi schermo) o dal pulsante puzzle, la riga **Riapri <estensione>** ripristina
    al volo la finestra esattamente dove l'avevi lasciata (o la chiude definitivamente con **✕**).
- **Finestre multiple indipendenti** (`0120`): permette di tenere aperte più finestre di Firefox contemporaneamente
  (affiancate in split-screen sullo stesso schermo oppure lasciando aperta una finestra su Samsung DeX mentre se ne
  usa un'altra sul telefono).
  - Dal menu **⋮ → Nuova finestra**, dalla **scorciatoia sull'icona di Firefox** nel launcher (pressione prolungata →
    *Nuova finestra*), con **Ctrl+N** oppure aprendo Firefox o un link esterno su un secondo schermo, si apre (o torna
    in primo piano) una finestra indipendente su quello schermo senza chiudere né spostare la finestra rimasta aperta
    sull'altro schermo (es. telefono e Samsung DeX). La finestra secondaria ha la propria tab strip, toolbar unificata
    (che rispetta la posizione in alto o in basso scelta in Firefox), **barra degli indirizzi con i suggerimenti di
    Firefox** (motore di ricerca, cronologia, segnalibri, schede aperte e link copiato negli appunti), estensioni,
    **download**, **aggiunta/rimozione segnalibri**, **Trova nella pagina** (**Ctrl+F**) e modalità desktop/mobile
    adattiva alle sue sole dimensioni.
  - Dal menu **⋮** della finestra secondaria hai inoltre accesso rapido a **Segnalibri**, **Cronologia**,
    **Download**, **Estensioni** e **Impostazioni** nella finestra principale.
  - Puoi spostare qualsiasi scheda tra la finestra principale e una finestra secondaria già aperta (o una nuova
    finestra): su qualsiasi schermo (telefono, split-screen o DeX) dal menu **⋮** (**Sposta scheda nell'altra
    finestra** / **Sposta in nuova finestra** / **Sposta nella finestra principale**) oppure dal menu contestuale di
    ogni scheda nella tab strip; ogni finestra gestisce esclusivamente le proprie schede senza conflitti.

## Versione di Firefox

La patch segue le **versioni stabili** di Firefox per Android: gli script scaricano automaticamente l'ultima
versione stabile pubblicata, cioè il tag `FIREFOX-ANDROID_<versione>_RELEASE` più recente (oggi **162.0**), che è
esattamente il codice da cui Mozilla compila Firefox per il Play Store. Il file [`UPSTREAM_BASE`](UPSTREAM_BASE)
indica il commit di Firefox su cui la patch è stata verificata l'ultima volta.

Per provare un'altra versione basta la variabile `FIREFOX_VERSION`: `beta`, `main` (Nightly) o un tag preciso, ad es.
`FIREFOX_VERSION=FIREFOX-ANDROID_162_0_RELEASE chrome-tabstrip/scripts/fetch-firefox.sh ~/firefox`.

## Patch obbligatorie e facoltative

Le patch sono in [`patches/`](patches) ed elencate, nell'ordine, in [`patches/series`](patches/series), con il nome
della funzione in italiano e in inglese (quello che compare nell'app e nelle Release):

- **obbligatorie**: `0001` (tab strip, siti desktop/mobile, aggiornamenti dall'app) e `0002`
  (funzioni facoltative e menu delle schede). Se non si applicano o non compilano, la compilazione su GitHub
  fallisce e resta disponibile l'ultima Release buona;
- **facoltative**: una per funzione. Su GitHub, quelle che non si applicano o non compilano vengono **saltate**: la
  Release esce lo stesso, ne elenca le funzioni mancanti e l'app lo dice prima di aggiornare.

Regole per le patch facoltative, che permettono di saltarne una senza toccare le altre:

- ognuna si applica e compila **sopra le sole patch obbligatorie**, qualunque altra facoltativa manchi; due
  facoltative non modificano mai le stesse righe (`apply.sh --check` lo verifica);
- ognuna definisce l'oggetto Kotlin `org.mozilla.fenix.patchfeatures.<Nome>Feature`, dove `<Nome>` viene dal nome del
  file (es. `0080-tab-groups.patch` → `TabGroupsFeature`), che implementa `PatchFeatureHooks`: è il suo punto di
  ingresso. Il codice delle patch obbligatorie chiama le funzioni facoltative solo attraverso `PatchFeatureHooks`
  (es. le voci del menu della scheda); se a una funzione serve un nuovo punto di aggancio, va aggiunto alla `0002`;
- `apply.sh` scrive in `patchfeatures/GeneratedPatchFeatures.kt` le funzioni incluse e mancanti e l'elenco dei loro
  oggetti: è generato, non fa parte di nessuna patch e non va modificato.

Per lavorare su una patch, applicala **per ultima** e rigenerala con `refresh.sh`, che rigenera sempre l'ultima
patch applicata:

```bash
chrome-tabstrip/scripts/apply.sh ~/firefox tab-groups                 # obbligatorie + solo quella facoltativa
# ... modifica il codice, compila, prova ...
chrome-tabstrip/scripts/refresh.sh ~/firefox                          # rigenera patches/0080-tab-groups.patch

chrome-tabstrip/scripts/refresh.sh ~/firefox 0100-nuova-funzione.patch  # crea una patch nuova con le modifiche
                                                                        # fatte sopra le patch applicate
chrome-tabstrip/scripts/unapply.sh ~/firefox tab-groups               # toglie solo quella facoltativa
```

Per modificare una patch obbligatoria, togli prima con `unapply.sh` quelle applicate dopo di lei.

## Uso rapido

Serve Linux o macOS con `git`, `python3` e circa **25 GB** liberi (sorgente ~6 GB, file di build, cache di Gradle e
`~/.mozbuild`). Al primo avvio `mach` scarica JDK e Android SDK in `~/.mozbuild`. Non serve compilare Gecko: si usa
l'"artifact build" (vengono scaricati i binari già compilati da Mozilla per quella versione).

```bash
# 1. Scarica il sorgente dell'ultima versione stabile di Firefox — ~6 GB
chrome-tabstrip/scripts/fetch-firefox.sh ~/firefox

# 2. Applica le patch (tutte; per scegliere le funzioni facoltative: apply.sh ~/firefox tab-groups ...)
chrome-tabstrip/scripts/apply.sh ~/firefox

# 3. Compila l'APK (prima volta ~30-60 minuti, poi molto meno)
chrome-tabstrip/scripts/build.sh ~/firefox

# 4. Installa sul telefono (debug USB attivo)
adb install -r ~/firefox/objdir-chrome-tabstrip/gradle/build/mobile/android/fenix/app/outputs/apk/release/*arm64-v8a*.apk
```

`mach` scarica anche un emulatore Android (~7 GB) che per l'APK non serve: se sei corto di spazio, lancia
`build.sh` con `PRUNE_EMULATOR=1` per cancellarlo a fine preparazione (verrà però riscaricato alla build successiva).

Varianti di `build.sh` (secondo argomento):

- `release` (predefinita): si installa come **Firefox** con il pacchetto dedicato `org.mozilla.firefox.tabstrip`,
  quindi può convivere con il Firefox del Play Store senza conflitti (per chi aggiorna dalle vecchie build del
  fork `org.mozilla.firefox`: sincronizza prima i dati, installa il nuovo APK a fianco e disinstalla il vecchio).
- `nightly`: stesso codice stabile, ma si installa come app separata "Firefox Nightly" (`org.mozilla.fenix`),
  utile per provare la patch tenendo il Firefox del Play Store.
- `debug`: più lenta, si installa come app separata (`org.mozilla.fenix.debug`), per sviluppo.

## Chiave di firma

Android accetta un aggiornamento solo se è firmato con la **stessa chiave** della versione installata.

- **APK compilati da GitHub** (sezione «Senza PC»): la chiave è in `chrome-tabstrip/signing/debug.keystore.enc`,
  cifrata con AES-256 e la password del secret `APK_SIGNING_PASSWORD`; il file da solo non serve a nulla.
- **APK compilati sul tuo computer**: sono firmati con la chiave di debug di Android, `~/.android/debug.keystore`,
  creata automaticamente alla prima compilazione. Conservala (fanne una copia di sicurezza). Le due chiavi sono
  diverse: non mescolare APK compilati da GitHub e dal computer sullo stesso telefono.

## Quando esce una nuova versione di Firefox

Firefox stabile si aggiorna ogni 4 settimane (più eventuali versioni correttive, es. 157.0.1):

```bash
chrome-tabstrip/scripts/unapply.sh ~/firefox        # toglie le patch
chrome-tabstrip/scripts/fetch-firefox.sh ~/firefox  # passa all'ultima versione stabile
chrome-tabstrip/scripts/apply.sh ~/firefox          # riapplica le patch
chrome-tabstrip/scripts/build.sh ~/firefox          # ricompila
```

`apply.sh` applica le patch nell'ordine di `patches/series`, ognuna prima così com'è e poi, se il codice di Firefox
è cambiato attorno alle modifiche, con un **merge a 3 vie**. Se restano conflitti, si ferma su quella patch:

1. apri i file elencati e risolvi le parti tra `<<<<<<<` e `>>>>>>>`;
2. esegui `chrome-tabstrip/scripts/refresh.sh ~/firefox`, che rigenera quella patch e aggiorna `UPSTREAM_BASE`;
3. rilancia `apply.sh ~/firefox` per applicare le patch rimanenti (quelle già applicate restano come sono);
4. fai commit delle patch aggiornate in questo repository.

Per verificare senza modificare nulla: `chrome-tabstrip/scripts/apply.sh ~/firefox --check` (le obbligatorie, ogni
facoltativa da sola sopra le obbligatorie, e tutte insieme).

Per eseguire i test unitari della patch (dopo `build.sh`, oppure con `chrome-tabstrip/scripts/ci-test.sh ~/firefox`):

```bash
cd ~/firefox
MOZCONFIG=$PWD/mozconfig-chrome-tabstrip ./mach gradle fenix:testDebugUnitTest \
    --tests 'org.mozilla.fenix.browser.tabstrip.*' --tests 'org.mozilla.fenix.browser.desktopmode.*' \
    --tests 'org.mozilla.fenix.selfupdate.*' --tests 'org.mozilla.fenix.patchfeatures.*' \
    --tests 'org.mozilla.fenix.ext.BaseBrowserFragmentTest'
```

## Automazione con GitHub Actions

Il workflow [`.github/workflows/chrome-tabstrip.yml`](../.github/workflows/chrome-tabstrip.yml):

- **ogni giorno** controlla l'ultima versione stabile di Firefox per Android: se una patch obbligatoria non si
  applica più, GitHub ti avvisa via e-mail; altrimenti, se quella versione non è ancora nelle Release, compila l'APK
  (riutilizzando la cache di Gradle tra una compilazione e l'altra), esegue i test unitari delle patch (`ci-test.sh`)
  e lo pubblica insieme a `update.json` (versione, firma e indirizzo dell'APK, funzioni incluse e mancanti, letti da
  Firefox per aggiornarsi);
- le patch **facoltative** che non si applicano vengono saltate; se una non compila, `ci-build.sh` risale dagli
  errori alla patch, la toglie e ricompila (al massimo 3 compilazioni; se gli errori non portano a nessuna patch
  facoltativa, le toglie tutte). La Release esce lo stesso, con l'elenco delle funzioni mancanti, e poi l'esecuzione
  finisce in errore, così arriva l'e-mail che avvisa di sistemare la patch;
- una Release con funzioni mancanti viene **ricompilata** (stessa versione di Firefox, `versionCode` più alto, quindi
  proposta come aggiornamento) appena le patch cambiano, cioè dopo che sono state sistemate; finché restano uguali
  non si ricompila, così non arriva un'e-mail al giorno;
- prima di pubblicare controlla che il `versionCode` del nuovo APK (le ore passate dal 2014 all'ora della
  compilazione) superi quello dell'ultima Release, altrimenti l'app non lo proporrebbe come aggiornamento: due
  compilazioni nella stessa ora si fermano qui, e basta rilanciare il workflow un'ora dopo;
- a ogni push che modifica le patch o gli script verifica che le patch si applichino;
- a mano (**Actions → Chrome-like tab strip → Run workflow**) fa le stesse cose (in *mode = release* accetta solo
  *variant = release*); con *mode = test* compila con una chiave temporanea e allega l'APK all'esecuzione invece di
  pubblicarlo (utile per provare una versione diversa con *version*, es. `beta`).

GitHub esegue le attività pianificate solo dal ramo predefinito (`main`) e le sospende dopo 60 giorni senza
modifiche al repository: in quel caso ti manda un'e-mail e basta riattivarle da **Actions**.

## Cosa toccano le patch

### `0001`: tab strip, siti desktop/mobile, aggiornamenti

File nuovi (`mobile/android/fenix/app/src/...`):

- `browser/tabstrip/AdaptiveTabStrip.kt` — decide, come Chrome, se la finestra attuale è abbastanza grande per la
  tab strip (e per i siti desktop), tenendo conto sia di `smallestScreenWidthDp` fuori dal multi-finestra (così i
  telefoni in orizzontale restano mobile) sia della modalità multi-finestra / Samsung DeX; è uno stato Compose
  aggiornato da `HomeActivity` a ogni cambio di configurazione (piega/apertura, rotazione, multi-finestra), così
  l'interfaccia si ricompone da sola.
- `browser/tabstrip/ChromeStyleTabStrip.kt` — la nuova tab strip in stile Chrome.
- `browser/desktopmode/AdaptiveDesktopModeMiddleware.kt` — fa sì che la versione desktop/mobile dei siti segua la
  finestra (al posto di `DesktopModeMiddleware`) e aggiorna le schede aperte quando cambia, ignorando le schede in
  fullscreen HTML5; `AdaptiveDesktopModeRepository.kt` salva la preferenza per schermo grande e piccolo e le schede con
  una versione scelta dal menu.
- `selfupdate/SelfUpdater.kt` — gli aggiornamenti dall'app, dalle Release di GitHub; `res/values/` e
  `res/values-it/self_update_strings.xml` — i testi delle finestre.
- `test/.../browser/tabstrip/AdaptiveTabStripTest.kt`, `TabStripModeToggleTest.kt`,
  `test/.../browser/desktopmode/AdaptiveDesktopModeMiddlewareTest.kt`, `AdaptiveDesktopModeRepositoryTest.kt`,
  `test/.../selfupdate/SelfUpdaterTest.kt` — test unitari.

Modifiche piccole ai file esistenti:

- `utils/Settings.kt` — `isTabStripEnabled` = preferenza utente (`isTabStripPreferenceEnabled`) **e** finestra
  abbastanza grande; rimosso il blocco per i pieghevoli.
- `HomeActivity.kt` — aggiorna `AdaptiveTabStrip` in `onCreate`, `onResume`, `onConfigurationChanged` e
  `onMultiWindowModeChanged` (saltando l'aggiornamento e il `recreate()` durante un video in fullscreen HTML5) e avvia
  `SelfUpdater`.
- `BrowserToolbarComposable.kt`, `HomeToolbarComposable.kt` — ricalcolano la visibilità della strip quando cambia
  la finestra e la mostrano/nascondono con un'animazione.
- `components/toolbar/BrowserToolbarMiddleware.kt`, `home/toolbar/BrowserToolbarMiddleware.kt` — ricostruiscono i
  pulsanti della toolbar anche quando la finestra cambia senza ruotare (tipico del Fold).
- `components/Core.kt` — usa `AdaptiveDesktopModeMiddleware`; `SiteSettingsFragment.kt` — l'interruttore «Richiedi
  sempre sito desktop» si aggiorna se si apre/chiude il telefono con la schermata aperta.
- `CustomizationFragment.kt` — l'interruttore e la posizione della strip nelle impostazioni usano la preferenza
  utente.
- `settings/about/AboutFragment.kt`, `AboutItem.kt` — la voce «Cerca aggiornamenti» in Informazioni su Firefox.
- `TabStrip.kt` (usa `ChromeStyleTabStripContent`), `TabStripState.kt` (stato di caricamento), `dimens.xml`
  (altezza 40dp).

### `0002`: funzioni facoltative e menu delle schede

File nuovi:

- `patchfeatures/PatchFeatures.kt` — le funzioni facoltative incluse e mancanti (`PatchFeatures`), il confronto con
  quelle di un aggiornamento (`PatchFeatureChanges`) e i punti di aggancio delle funzioni (`PatchFeatureHooks`);
  `PatchFeaturesDialog.kt` — la voce «Funzioni della patch» di Informazioni su Firefox.
- `browser/tabstrip/TabStripTabMenu.kt` — il menu della scheda nella tab strip.
- `res/values/` e `res/values-it/patch_features_strings.xml` — i testi.
- `test/.../patchfeatures/PatchFeaturesTest.kt`, `test/.../browser/tabstrip/TabStripTabMenuTest.kt` — test unitari.

Modifiche ai file della `0001`: `SelfUpdater.kt` (funzioni mancanti nella finestra dell'aggiornamento, «Salta
questa versione»), `ChromeStyleTabStrip.kt` (menu con la pressione prolungata), `AboutFragment.kt`, `AboutItem.kt`
(voce «Funzioni della patch»).

Modifiche piccole ai file esistenti: `TabStrip.kt` (azioni del menu; il "+" lascia aprire la nuova scheda alle
funzioni facoltative, con `PatchFeatureHooks.openNewTab`), `BaseBrowserFragment.kt`, `HomeFragment.kt`
(messaggio «Schede chiuse» con Annulla dopo «Chiudi le altre schede»), `HomeActivity.kt` (i tasti passano prima dalle
funzioni facoltative, `PatchFeatureHooks.onKeyEvent`, che compaiono anche nella schermata delle scorciatoie di
Android, `PatchFeatureHooks.keyboardShortcuts`), `MenuFragment.kt` (una funzione facoltativa può mostrare il
menu in un'altra finestra, `PatchFeatureHooks.menuDialog`: in quel caso niente maniglia e angoli tutti arrotondati;
in cima al menu, sopra le voci di Firefox, compaiono le voci delle funzioni facoltative con `PatchFeatureHooks.MainMenuItems`),
`CustomizationFragment.kt`
(preferenze delle funzioni facoltative in Impostazioni → Personalizza, `PatchFeatureHooks.addCustomizationPreferences`);
in `HomeActivity.kt` anche l'avvio delle funzioni facoltative (`PatchFeatureHooks.onActivityCreated`).
`Analytics.kt` lascia a una funzione facoltativa decidere dove vanno le segnalazioni dei crash
(`PatchFeatureHooks.crashReporting`). `ChromeStyleTabStrip.kt` (della `0001`) lascia aggiungere qualcosa a ogni scheda (`PatchFeatureHooks.TabStripTab`, con
le azioni chiudi e mostra il menu), icone dopo il titolo (`PatchFeatureHooks.TabStripTabIcons`) e qualcosa alla lista
delle schede (`PatchFeatureHooks.tabStripModifier`); una funzione facoltativa può anche disporre la tab strip, con
elementi propri tra le schede e schede nascoste (`PatchFeatureHooks.tabStripEntries`, `isTabHidden`).
`AppRequestInterceptor.kt` passa alle funzioni facoltative le pagine che si aprono e quelle che non si aprono
(`PatchFeatureHooks.onLoadRequest`, `onLoadError`).
`BrowserToolbarComposable.kt` e `HomeToolbarComposable.kt` mostrano accanto alla barra degli indirizzi le righe delle
funzioni facoltative (`PatchFeatureHooks.AddressBarRow`), `ext/Fragment.kt` ne conta l'altezza nello spazio che le
pagine lasciano alle barre (`PatchFeatureHooks.addressBarRowHeight`) e `BaseBrowserFragment.kt` lo ricalcola quando
cambia (`PatchFeatureHooks.onAddressBarRowsChanged`).

### `0010`: nuova scheda con la barra degli indirizzi attiva (facoltativa)

Solo file nuovi: `patchfeatures/NewTabFocusFeature.kt` apre la nuova scheda come Firefox (una scheda con la home, se
la home è mostrata in una scheda propria) e poi mostra la home con la barra degli indirizzi selezionata
(`focusOnAddressBar`, lo stesso argomento che Firefox usa altrove); `test/.../NewTabFocusFeatureTest.kt`.

### `0020`: scorciatoie da tastiera fisica (facoltativa)

Solo file nuovi: `patchfeatures/KeyboardShortcuts.kt` (dai tasti alla scorciatoia, scelta della scheda, Alt premuto da
solo), `KeyboardShortcutsFeature.kt` (le azioni, fatte come le fa Firefox: ad es. il segnalibro come il pulsante della
toolbar, il menu come il tasto Menu), `res/values/` e `res/values-it/keyboard_shortcuts_strings.xml`,
`test/.../KeyboardShortcutsTest.kt`.

### `0030`: menu a tendina sugli schermi grandi (facoltativa)

Solo file nuovi: `patchfeatures/DropdownMenuFeature.kt` (la finestra a tendina e la sua posizione) e
`test/.../DropdownMenuFeatureTest.kt`.

### `0040`: zoom delle pagine come su computer (facoltativa)

Solo file nuovi: `assets/extensions/chrome-tabstrip-zoom/` (l'estensione interna: lo script in background riceve gli
zoom dall'app e li manda alle pagine, lo script delle pagine applica `zoom` all'elemento radice),
`patchfeatures/PageZoom.kt` (livelli, zoom per sito, scorciatoie), `PageZoomFeature.kt` (installazione
dell'estensione, impostazioni salvate, riga del menu, preferenze, Ctrl + / − / 0), `res/values/` e
`res/values-it/page_zoom_strings.xml`, `test/.../PageZoomTest.kt`.

### `0050`: barra dei segnalibri (facoltativa)

Solo file nuovi: `patchfeatures/BookmarksBar.kt` (cosa mostrare, quanti segnalibri entrano, Ctrl+Shift+B),
`BookmarksBarContent.kt` (la barra, i menu delle cartelle e del pulsante », il menu del segnalibro, i clic del mouse),
`BookmarksBarFeature.kt` (lettura della cartella «Barra dei segnalibri» di Places e aggiornamento dopo ogni
sincronizzazione, apertura dei segnalibri come fa la home, impostazione), `res/values/` e
`res/values-it/bookmarks_bar_strings.xml`, `test/.../BookmarksBarTest.kt`.

### `0060`: mouse e trackpad (facoltativa)

Solo file nuovi: `patchfeatures/Mouse.kt` (scorrimento con la rotella, posizione del suggerimento, sito della scheda),
`MouseFeature.kt` (clic centrale e destro e suggerimento sulle schede, rotella sulla tab strip),
`test/.../MouseTest.kt`.

### `0070`: icona audio sulle schede (facoltativa)

Solo file nuovi: `patchfeatures/TabAudio.kt` (quale icona mostrare dallo stato della «media session» della scheda),
`TabAudioFeature.kt` (l'icona, il tocco e la voce del menu della scheda, che silenziano con il controller della media
session), `res/values/` e `res/values-it/tab_audio_strings.xml`, `test/.../TabAudioTest.kt`.

### `0080`: gruppi di schede nella tab strip (facoltativa)

Solo file nuovi: `patchfeatures/TabGroups.kt` (disposizione della tab strip con etichette e gruppi chiusi, schede da
tenere vicine, scheda da selezionare uscendo da un gruppo), `TabGroupsFeature.kt` (gruppi letti dall'archivio di
Firefox, `TabGroupRepository`; etichette, sottolineatura, menu, gruppi chiusi ricordati, gruppi attivi), `res/values/` e
`res/values-it/tab_groups_strings.xml`, `test/.../TabGroupsTest.kt`. Per «Aggiungi a un gruppo» e «Modifica» usa la
schermata dei gruppi di Firefox (`TabGroupFlowFragment`). La `0020` salta con Ctrl+Tab le schede nascoste.

### `0090`: segnalazioni dei crash su GitHub (facoltativa)

Solo file nuovi: `patchfeatures/CrashReports.kt` (titolo, dettagli e stack della issue, indirizzo entro il limite di
lunghezza di GitHub), `CrashReportsFeature.kt` (il servizio che sostituisce quello di Mozilla e mostra la notifica),
`res/values/` e `res/values-it/crash_reports_strings.xml`, `test/.../CrashReportsTest.kt`.

### `0100`: indirizzi senza «www.» (facoltativa)

Solo file nuovi: `patchfeatures/WwwFallbackFeature.kt` (ricorda l'ultimo indirizzo che Firefox ha chiesto di aprire
in ogni scheda, con `PatchFeatureHooks.onLoadRequest`; quando fallisce, `PatchFeatureHooks.onLoadError`, controlla
dominio e DNS dell'indirizzo con «www.», aspetta la pagina di errore e la sostituisce) e
`test/.../WwwFallbackTest.kt`. Da solo, Gecko prova l'indirizzo con «www.» solo quando il certificato del sito è
valido per quell'indirizzo.

## Differenze rispetto a Chrome

- Chrome riavvia sempre l'activity quando il Fold passa da "telefono" a "tablet"; qui succede solo se la barra
  degli indirizzi deve cambiare posizione, altrimenti il passaggio avviene al volo.
- Colori, icone e caratteri sono quelli di Firefox, non di Google.
- I gruppi di schede nella strip (funzione `0080`) sono quelli di Firefox, con i loro colori; non si trascina una
  scheda dentro o fuori da un gruppo. Al passaggio del mouse c'è un suggerimento con titolo e sito (funzione `0060`),
  non l'anteprima della pagina.
