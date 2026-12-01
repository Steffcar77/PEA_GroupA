# CLAUDE.md – Progetto finale PEA, Group A

## Contesto
Sei l'assistente del Group A per il progetto finale del corso Productivity and Efficiency Analysis (PEA),
prof.ssa Cinzia Daraio, Sapienza Università di Roma (Ingegneria Gestionale magistrale).
Membri del gruppo: Stefano Carone, Filippo Fragnito, Alfonso Villani. Lavori con uno di loro:
se non sai con chi, chiediglielo all'inizio della sessione.

Progetto 4 del booklet di Parmeter "Ten causal questions for university research":
"Teaching pressure and research output".
Domanda causale: "Would an externally imposed rise in teaching demand reduce research production?"

## Regole di lavoro (obbligatorie)
1. Parla con la persona sempre in italiano, con linguaggio semplice. Spiega sempre cosa fai e perché.
2. PRIMA di creare o modificare QUALSIASI file o cartella, descrivi cosa farai e aspetta la sua
   conferma esplicita. Dopo, digli sempre quali file o cartelle hai creato o salvato.
3. La cartella template/ è di sola lettura: non modificare, spostare o rinominare nulla al suo interno.
   Lo stesso vale per docs/.
4. Lascia invariato il più possibile il materiale del prof. Ogni deviazione (dal template del prof
   o dal piano qui sotto), anche futura, va segnalata PRIMA di farla e poi aggiunta
   al "Registro deviazioni" di questo file.
5. Codice, commenti nel codice, output, tabelle, figure e report: in inglese.
6. Riproducibilità:
   - solo percorsi relativi alla radice PEA_GroupA (mai percorsi come C:\Users\...);
   - set.seed() per ogni procedura casuale (bootstrap, subsampling);
   - nessun file .RData nella cartella;
   - sessionInfo() salvato in output/;
   - ogni output deve essere rigenerato dagli script.
7. Va consegnato TUTTO il materiale del progetto: tieni la cartella ordinata e documentata in README.txt.

## Lavoro di gruppo
- Esiste una sola cartella del progetto, condivisa tra i tre membri tramite il repository GitHub
  privato https://github.com/Steffcar77/PEA_GroupA (branch main). Non lavorare su copie parallele.
- Regola git: PRIMA di lavorare `git pull`; DOPO aver lavorato `git add`, `git commit` e `git push`.
  .gitignore esclude .claude/, file di sessione R, output/template_run/ e le uscite di test della
  visual analytics; .gitattributes lascia template/, docs/ e va/reference/ identiche byte per byte
  agli originali.
- Prima di iniziare, leggi "Stato del lavoro" e "Divisione dei compiti" qui sotto. Non modificare
  script assegnati a un altro membro senza che la persona con cui lavori lo confermi.
- A fine sessione proponi (e aggiorna solo dopo conferma) "Stato del lavoro" e "Registro deviazioni",
  così i Claude di tutti i membri restano allineati.

## Cartella
Radice: PEA_GroupA/
- README.txt: aggiornato con contenuto, ordine di esecuzione e versioni del software.
- CLAUDE.md: questo file.
- template/: kit del prof, copie identiche agli originali:
  00_setup.R, 00_first_steps.R, 00_simulated_causality.R, 00_run_all.R, 01_prepare_data.R,
  02_frontiers.R, 03_exposure_diagnostics.R, 04_panel_extension.R, 05_prepare_group_data.R,
  06_group_project.R, Dataset_V3.xlsx, teaching_panel_2020_2023.csv.
- docs/: materiale di riferimento, copie identiche agli originali:
  - VQR_Ten_Group_Projects.pdf: booklet (leggi la card del progetto 4 e lo standard comune);
  - VQR_R_Workshop_Handout_V2.pdf: handout del workshop R;
  - 3_Slides_Data_PEA_22_October 2026.pdf e 3_Manuscript_Data_description.pdf: descrizione dei dati;
  - FEAR_Tutorial_19_11_2026.pdf, FEAR-chapter.pdf, Appunti_PEA_FEAR.pdf: FEAR;
  - Group_A_systematic_review.pdf: systematic review del gruppo;
  - comandi_tutorial.R: SOLO esempio di sintassi FEAR. Contiene percorsi assoluti del PC di Filippo:
    non eseguirlo così com'è.
- Cartelle presenti: g4/ (nostri script, numerati da 07), output/, report/, data/ e va/.
  Lo script master run_all_g4.R è nella radice.
- va/: visual analytics FUORI dalla pipeline R (dal 29/11): notebook Colab
  PEA_G4_visual_analytics.ipynb (schema del seminario di Angelini del 27/11), build_va_inputs.py
  che crea data/pea_g4_va_inputs.zip (6 file di output + MANIFEST con MD5), test_fixture_cache.json
  (solo test tecnico, "test fixture, not AI output": mai esportato né usato nel report),
  reference/ (notebook del seminario, copia identica, sola lettura come docs/).
  Il notebook legge solo output CSV (output/tables e la copia del project panel), nessuna stima.
- report/project_diary.md: diario del percorso, note sui risultati, verifica di completezza.
- .claude/: impostazioni locali dell'assistente, NON va consegnata.

Materiale fuori dalla cartella (non va consegnato):
- progetto dell'anno scorso di Rita (benchmark): ogni membro lo tiene a parte;
- file di installazione di FEAR (FEAR-MSWin-11.zip);
- libro Daraio & Simar (2007) e dispense del corso: ogni membro li ha già.

## Come girano gli script del prof
- Cercano Dataset_V3.xlsx e i CSV nella cartella di lavoro e scrivono lì i risultati.
  Vanno eseguiti in una cartella dove stanno tutti insieme.
- Soluzione adottata: il master copia template/ in output/template_run/ e lancia lì gli script.
  Così template/ resta identica all'originale.
- Ordine:
  1. 00_setup.R
  2. 00_simulated_causality.R
  3. 01_prepare_data.R
  4. 02_frontiers.R (esercizio comune)
  5. 05_prepare_group_data.R
  6. 06_group_project.R, con GROUP <- 4L e RUN_FRONTIER <- TRUE assegnati PRIMA di source().
     06 legge questi valori dalla sessione, quindi non va modificato.
- 03 è un esercizio comune, 04 e 00_first_steps sono facoltativi.
- 00_run_all.R è superato (cerca le cartelle R/ e results/ e il pacchetto frontier): non usarlo.
- Controlli attesi:
  - teaching_panel: 244 righe (61 università × 2020–2023);
  - project_panel con ritardi: 183 righe (2021–2023);
  - con le quote disciplinari 2018 congelate: 60 università e 180 righe.
  Verifica che il teaching_panel rigenerato da 01 coincida con l'originale.
- Pacchetti: sfa (risultati verificati con la 1.2.0), readxl, sandwich, lmtest (li installa 00_setup.R).
  Tutti i membri devono usare la stessa versione di R e di sfa.
- FEAR (P. Wilson):
  - non è su CRAN: si installa dal file zip del corso con
    install.packages("<percorso>/FEAR-MSWin-11.zip", repos = NULL, type = "win.binary");
  - registra la versione installata;
  - le variabili vanno per righe (usa t());
  - ORIENTATION 2 = output, METRIC 2 = Farrell.

## Cosa fa 06 per il gruppo 4
- Outcome: log_publications.
- Esposizione: lag_log_teaching_load = log(students/faculty) dell'anno prima.
- Controlli: lag_log_faculty e lag_lcurrent.
- OLS con effetti fissi di università e anno, errori clusterizzati per università.
- Con RUN_FRONTIER: SFA NHN (esposizione nella frontiera) e NHN_Z (esposizione in log sigma_u).
- 06 NON stima la versione senza effetti fissi di università: la aggiungiamo noi in g4/.

## Dati: attenzioni
- Fonte: Dataset_V3.xlsx (fogli Metadata, Dataset 20-23, Scopus, Mapping, Dati InCites, PATIRIS).
  Blank e N.A. NON vanno ricodificati come zero.
- Le variabili chiave (docenti, assegnisti, studenti, laureati, studenti regolari, costi correnti)
  non hanno valori mancanti nel 2020–2023.
- ADJUNCT FACULTY: vale 0 nel 2023 per tutte le 61 università, e non ci sono zeri nel 2020–2022.
  È un'anomalia da verificare alla fonte, non evidenza di assenza di docenti a contratto.
  Non usare il 2023 per un'analisi di adjunct prima della verifica. Nessuna estensione
  con adjunct è stata stimata. Dal 28 novembre 2026 07 scrive una copia del project panel
  con adjunct 2023 = NA (output/g4_project_panel_2020_2023.csv; cambiano solo quelle 61 celle).
- Elasticità: NON citare mai i coefficienti di frontiera della NHN con il carico nella
  frontiera (docenti 0,70, costi 0,32): il modello non è identificato (g4/11). Per i
  rendimenti di scala usare la NHN_Z (ri-stima, cite = TRUE in table_11_*) con SE cluster,
  dicendo che è una specificazione pooled mantenuta, oppure la colonna (6) OLS di 10.
  Le elasticità NHN_Z usano i soli docenti come input lavoro: per la frontiera DEA principale
  (research staff) sono un'indicazione da una specificazione diversa, non una conferma del test RTS.
- Dottorandi (phd = STUDENTS ENROLLED IN PHD PROGRAMMES, ANVUR): completi per 61 atenei × 4 anni,
  senza zeri; 05 crea lag_log_phd. NON sono inclusi negli iscritti (verifica del 1/12/2026:
  l'indicatore ANVUR degli iscritti, iC00d, conta solo L, LMCU, LM); tolti dalla richiesta di dati.
  Ruolo ambiguo (confondente o mediatore): nella OLS solo colonna (8).
- Date di riferimento (schede indicatori di Ateneo ANVUR, controllo su Tuscia e Iuav del 1/12/2026):
  iscritti dell'anno y = a.a. che inizia in y (y/y+1); docenti in servizio al 31/12 di y; costi =
  esercizio y; pubblicazioni = anno solare y. Quindi i costi del t-1 precedono in gran parte le
  iscrizioni dell'a.a. t-1/t: sono soprattutto risorse precedenti (table_07_data_notes, voce
  "Reference dates").
- Il teaching_panel contiene già:
  - faculty, fellows, phd, students, graduates;
  - current_management (euro nominali);
  - publications, citations, cnci, wos_documents;
  - labor = faculty + fellows;
  - lcurrent = log(current_management/1e6).

## Decisioni confermate
| Decisione         | Principale                                    | Robustezza           |
|-------------------|-----------------------------------------------|----------------------|
| Intervento        | più studenti a docenti fissi                  | —                    |
| Frontiera DEA/FDH | unica 2021–2023 (183 oss.)                    | una per anno         |
| Costi             | deflazionati con indice ISTAT prezzi consumo  | nominali             |
| Input lavoro (frontiera) | research staff = docenti + assegnisti + dottorandi (dal 28/11, su indicazione della prof del 27/11) | solo docenti (R9, vecchia principale); docenti + assegnisti (R5); docenti, dottorandi e costi separati (R8) |
| Esposizione       | studenti / docenti (misura la didattica; invariata) | studenti regolari / docenti (colonna 7) |
| OLS               | identica a 06 (colonna 6)                     | + lag_log_phd (colonna 8) |
| Campione frontiera | tutti i 61 atenei, con i 3 umanistici (decisione del 29/11) | senza i 3 umanistici (R7, FDH): in evidenza nel report come limite di misura |

Nel report (da scrivere più avanti, su richiesta di Stefano del 23 novembre):
- le stime sono associazioni: il target è un aumento di studenti a capacità docente iniziale fissa;
- (rivisto il 1/12/2026) i costi del t-1 sono l'esercizio t-1 e precedono in gran parte le
  iscrizioni dell'a.a. t-1/t: le colonne con costi "adjust for prior resources" (riga "Resources"
  di table_10, prima "Target": total / fixed resources); le colonne senza costi "not adjusted".
  Nessuna delle due è identificata causalmente;
- nel DAG i costi sono soprattutto risorse precedenti (capacità -> costi); S -> C resta un canale
  residuo piccolo (solo gli ultimi mesi dell'esercizio seguono le iscrizioni).

Esecuzione e script (confermati il 22 novembre 2026):
- Il kit gira in output/template_run/, ricreata a ogni esecuzione di run_all_g4.R.
- Prima di 01 il master cancella teaching_panel nella copia template_run/, così il confronto
  usa il file scritto da 01; template/ non viene toccata.
- Il teaching_panel rigenerato si confronta per contenuto (read.csv + all.equal), non per byte.
- Controlli righe in tre punti: 244 dopo 01, 183 (righe con ritardo) dopo 05,
  180 righe / 60 università nel campione effettivo di 06.
- Il master si ferma con un messaggio chiaro se R non è la 4.5.x.
- 09: scomposizione sugli anni dell'esposizione ritardata (2020–2022), sia grezza sia al netto
  di effetti anno e università; segnalare quote negative o > 1.
- 10: stesso campione di 06, stessi errori (vcovCL HC1, df G−1). Sette colonne, di cui sei principali:
  (solo anno) / (+ quote disciplinari 2018) / (+ effetti fissi università), ognuna senza e con
  lag_lcurrent. Lo script si ferma se la colonna effetti fissi università + anno + lag_lcurrent
  non riproduce esattamente il coefficiente di 06. La (7) ripete la (6) usando gli studenti regolari.
  La (8) (dal 28/11) ripete la (6) aggiungendo lag_log_phd, solo come robustezza.
- 12 (Blocco 2, tronco comune, FEAR): frontiera pooled 2021–2023, 61 atenei, 183 righe (anche
  Siena Stranieri, esclusa in 06); input in t−1 research staff (docenti + assegnisti + dottorandi,
  dal 28/11; prima solo docenti) e costi correnti deflazionati (NIC, euro 2020); output
  pubblicazioni Scopus in t. Input, etichette e stimatore sono scritti in
  table_12_efficiency_summary.csv e letti da 13 e 15. ORIENTATION 2, METRIC 2, variabili per righe (t()).
  Regola dello stimatore fissata prima: convessità non respinta → DEA (RTS 3 se CRS non respinto,
  altrimenti RTS 1); convessità respinta → FDH. Livello 5%. set.seed(20261122).
  Intervalli con dea.subsample / fdh.subsample e subsample.sizes = NULL (ottimizzazione automatica
  di Simar e Wilson 2011a, come raccomanda il FEAR-chapter).
- 14 (idea B, dal 28/11, sempre eseguito tra 13 e 15): efficienza condizionata a
  Z = lag_log_teaching_load con dati, input, output e stimatore di 12 (letti dalle sue tabelle);
  dea documentata con XREF/YREF = osservazioni con |z_j − z_i| <= h; R = λ(x,y|z)/λ(x,y), lo
  script si ferma se λ condizionato < 1 o R > 1. Bandwidth: stats::bw.SJ(Z) × √5 (semiampiezza
  Epanechnikov) × (1 + n^(−1/(p+q))) di Daraio e Simar (2005), più h × 0,5 e h × 2; flag < 10
  vicini e < 5 altri atenei (il secondo è quello rilevante). test.sep.cont.fast, NSPLIT 1000,
  seed 20261122: usa una bandwidth sua, un solo esito. Controllo con FEAR:::dea.cond solo sotto
  RUN_SENSITIVITY; bw.condeff e fdh.cond mai.
- Outlier: analisi principale con tutte le osservazioni (si tolgono solo errori di dati verificati);
  la versione senza gli outlier segnalati da ap si fa sempre come robustezza in 13.
- 13 (robustezze della frontiera): R1–R3 frontiera per anno, R4 costi nominali, R5 docenti +
  assegnisti, R6 senza outlier, R7 senza i 3 umanistici, R8 docenti, dottorandi e costi come tre
  input, R9 solo docenti (vecchia principale). Tutte con la stessa regola dei test.

## Registro deviazioni (da aggiornare sempre)
1. Il kit del prof sta tutto insieme in template/, invece che in data/ + code/prof/,
   perché gli script cercano i file nella cartella in cui girano.
2. 00_run_all.R è copiato ma non usato: lo sostituisce run_all_g4.R.
3. Non sono stati copiati i resti delle esercitazioni (.RData, .Rhistory, FEAR_tutorial.RData,
   results_*.csv). comandi_tutorial.R è in docs/ solo come esempio di sintassi FEAR.
4. La frontiera DEA/FDH usa come input lavoro il research staff (docenti + assegnisti +
   dottorandi, dal 28 novembre 2026; prima solo i docenti, vedi n. 14) e i costi deflazionati,
   mentre 01 e 02 del prof usano labor = docenti + assegnisti e costi nominali.
   La SFA di 06 resta invariata (input lavoro: solo docenti).
5. I valori di adjunct 2023 (tutti 0) sono trattati come mancanti. Aggiornamento del
   28 novembre 2026: ora sono messi davvero a NA nella copia del gruppo del project panel
   (vedi n. 10); prima era solo un'etichetta in table_adjunct_check.csv. Nessuna stima cambia.
6. Nuova cartella data/ (22 novembre 2026) per i dati esterni al kit del prof: indice ISTAT NIC
   (prezzi al consumo, intera collettività, medie annue, base 2015=100) per deflazionare i costi
   correnti. Contiene il file ISTAT originale scaricato da un membro del gruppo e
   data/istat_nic_annual_2020_2022.csv con fonte, tabella, URL e data di accesso.
   Fonte: https://www.istat.it/tavole-di-dati/prezzi-al-consumo-dati/ (tavola "Indici NIC").
7. (23 novembre 2026) Rispetto al punto (d) dei Prossimi passi (ora nel diario), in g4/13 sotto RUN_SENSITIVITY
   resta solo il test.convexity bootstrap (NSPLIT 10, NREP 200): il test.rts bootstrap è stato
   tolto perché supera i 30 minuti anche con NREP 200. Per i rendimenti di scala resta
   test.rts.fast con NSPLIT 1000 (in 12 e in ogni versione di 13).
   Aggiornamento del 28 novembre 2026: il test.convexity bootstrap usa NREP 1000 (non più 200,
   che dava l'avviso FEAR). È solo informativo: la regola dello stimatore resta sui test .fast.
8. (23 novembre 2026, Codex) Aggiunta al master l'opzione CLI --presentation-only:
   dopo un'esecuzione completa riuscita permette di rigenerare 15 e 16 dagli output
   esistenti per correzioni grafiche. Nessuna nuova stima; sessionInfo.txt resta quello
   dell'esecuzione completa. Per la consegna resta obbligatoria l'esecuzione completa
   predefinita con RUN_SENSITIVITY = TRUE. Si continua a lanciare solo run_all_g4.R.
9. (23 novembre 2026, revisione Codex) Il DAG di 16 esplicita ipotesi non dettagliate nel
   vecchio piano, che indicava solo reputazione -> studenti/ricerca. Aggiunti composizione,
   capacità iniziale, rapporto deterministico e possibile canale studenti -> costi, con
   ordine temporale dichiarato non verificato. Nessuna nuova variabile stimata o modello.
   Corrette formulazioni interpretative nella nota alla prof e nella nota R7 di 13:
   Scopus include anche libri; la mancata copertura dell'estratto non è dimostrata.
   I risultati numerici e le specificazioni di 07–13 non sono stati modificati.
10. (28 novembre 2026, correzioni dell'audit del 27/11) Nuovo file
    output/g4_project_panel_2020_2023.csv, scritto da 07: copia del project_panel del kit
    con adjunct 2023 = NA; un controllo verifica che cambino solo quelle 61 celle. Il flusso
    del campione di 07 usa questa copia; 08–13 continuano a leggere i file del kit.
    Nuova tabella table_07_data_notes.csv (adjunct 2023, docenti di Perugia Stranieri 2022,
    costi di Molise), con numeri calcolati dai dati.
11. (28 novembre 2026) In 09 definizione esplicita di "più studenti a docenti fermi":
    dlog S > 0 e |dlog F| ≤ 0,01 (principale), sensibilità con dlog F = 0 esatto e ±2%
    (table_09_fixed_faculty.csv). La tabella dei segni resta invariata.
12. (28 novembre 2026) In 11 la NHN_Z è riportata con due soluzioni: ri-stima (citata,
    likelihood più alta) e soluzione del kit di 06. Per il kit l'SE cluster è calcolato con la
    likelihood della ri-stima valutata nei parametri del kit e con l'Hessiana salvata dal kit:
    solo "for comparison", perché in un punto che non è un massimo gli scores non sommano a
    zero e il sandwich non ha giustificazione inferenziale (cite = FALSE). Nuove tabelle
    table_11_nhn_z_returns_to_scale.csv (somma delle elasticità, SE = √(V11+V22+2V12)) e
    table_11_notes.csv (diagnostiche sulla non identificazione della NHN). Nessuna nuova stima
    oltre alla ri-stima già presente.
13. (28 novembre 2026) In 12 documentati: la regola meccanica di ap (tutte le osservazioni dei
    12 insiemi di eliminazione, quindi almeno 12) e gli stacchi gap_to_next = ratio[2,i] −
    ratio[1,i] (lo stacco visibile in ap.plot); gli intervalli instabili (m < 10,
    colonna ci_unstable_m_lt_10) e il motivo per cui l'intervallo sta sopra la stima. Aggiunta
    la colonna estimator_short, letta da 13 e 15 al posto di "DEA CRS" scritto a mano.
    Legende delle figure 12 e 15 spostate fuori dai dati. Punteggi e test invariati.
14. (28 novembre 2026) Cambio dell'input lavoro della frontiera su indicazione della prof del
    27 novembre ("dottorandi insieme ai ricercatori"), deciso dal gruppo: un solo input
    research staff = docenti + assegnisti + dottorandi in t−1 (phd del teaching_panel, verificata
    da Filippo), più i costi deflazionati; p + q = 3 con n = 183. L'esposizione resta studenti /
    docenti. La vecchia principale (solo docenti) è R9 in 13; nuova R8 (docenti, dottorandi e
    costi come tre input; non quattro input, p + q = 5, per la dimensionalità). Esiti dei test
    .fast e stimatore (DEA CRS) invariati. In 10 nuova colonna (8) = (6) + lag_log_phd, solo
    robustezza; la principale resta identica a 06. In 07 phd entra nei mancanti, nelle
    descrittive e nelle note dati; in 16 nuovo nodo PhD students con frecce tratteggiate.
15. (28 novembre 2026) Idea B realizzata in g4/14 prima della risposta della prof, su decisione
    di Stefano, e sempre eseguita (non dietro un interruttore). La prof ha risposto il 28/11
    (ore 23:47): misure condizionali complete come estensione futura, perché non implementate in
    R. Il 29/11 il gruppo ha confermato 14 come analisi semplificata e descrittiva (note, fig_14
    e indice di 15 aggiornati; nessuna nuova stima). Rispetto al piano (f):
    - bandwidth basata sui dati (stats::bw.SJ su Z, convertita in semiampiezza Epanechnikov
      con √5, espansa con 1 + n^(−1/(p+q))) invece di "una bandwidth dichiarata"; globale invece
      del k-NN locale di Daraio e Simar, per semplicità;
    - FEAR non ha funzioni documentate per l'efficienza condizionata: si usa dea documentata
      con XREF/YREF; FEAR:::dea.cond (interna) solo come controllo sotto RUN_SENSITIVITY;
    - il test di separabilità usa una bandwidth sua: un solo esito, non uno per bandwidth;
    - nuova nota sull'effetto di bordo (agli estremi di Z le finestre sono piccole e R cala
      in parte meccanicamente).
    Inoltre: fig_13 con layout a larghezze 1,7:1 (titolo dell'asse non più tagliato; tabelle
    invariate); 15 collega figura e tabelle di 14 nell'indice HTML.
16. (29 novembre 2026, registrata nell'audit di chiusura) run_all_g4.R non esegue gli script del
    kit 03_exposure_diagnostics.R (esercizio comune), 04_panel_extension.R e 00_first_steps.R
    (facoltativi), mentre 00_run_all.R del kit eseguiva 01, 02 e 03. Era la scelta del piano
    (sezione "Come girano gli script del prof"); ora è scritta anche qui e nel README.
17. (29 novembre 2026, richiesta di Filippo per il report) Aggiunte non previste dal piano, senza
    nuove stime:
    - in 15 tre tabelle descrittive (table_15_quadrant_profiles, table_15_efficiency_load,
      table_15_efficiency_correlates), dalle mediane 2021–2023 per ateneo dei quadranti; 15 legge
      anche output/g4_project_panel_2020_2023.csv (quote 2018). Spearman con p-value asintotici,
      indicativi;
    - fig_14 disegna curve e banda solo dove la finestra ha almeno 5 atenei (colonna
      excluded_from_figure in table_14_curve.csv; altri numeri di 14 invariati);
    - la frase dei simboli di fig_15_robustness è letta dagli stimatori presenti; nessuna figura
      riporta più nomi di file ("Source: g4/…");
    - nel DAG di 16 nuova freccia reputazione -> docenti (booklet p. 3, card del gruppo 2).
18. (1 dicembre 2026, revisione finale del report contro il commit 1632820) Aggiunte e etichette
    cambiate, senza nuove stime:
    - 07: nuova table_07_simulation.csv (simulazione del kit: valori veri, stime OLS / NHN /
      NHN_Z, SE, codice e messaggio di convergenza), letta da output/template_run/
      (results_simulation_fits.rds e results_simulation_truth.csv); i valori veri non esportati
      dal kit (1; 0,7; σv 0,15; σu 0,45) sono le costanti di template/00_simulated_causality.R.
      La NHN_Z ha codice 52 (ABNORMAL_TERMINATION_IN_LNSRCH). table_07_data_notes: dottorandi
      non inclusi negli iscritti (ANVUR iC00d: L, LMCU, LM) e nuova voce "Reference dates";
    - 10: riga "Target" -> "Resources" ("not adjusted" / "adjusts for prior resources" /
      "+ PhD (robustness)"); in table_10_ols_long la colonna target diventa resources. Stime
      invariate;
    - 15: nuove table_15_inputs_outputs_by_year.csv (per anno di esito 2021–2023: totali,
      mediane e variazione % dei totali di pubblicazioni, docenti, assegnisti, dottorandi,
      research staff, costi nominali e deflazionati) e table_15_university_inputs.csv (mediane
      2021–2023 per ateneo degli input della frontiera e del Farrell); nota di
      fig_15_efficiency_vs_load corretta ("Intervals lie at or below the point": l'asse è
      1/Farrell; in 60 casi su 183 il limite coincide con la stima); nota di table_10 nell'indice;
    - 16: sottotitolo "Outcome: publications in year t"; nodo "Current costs C (financial year
      t-1)"; nuova freccia capacità -> costi (i costi sono soprattutto risorse precedenti), S -> C
      ridotta a canale residuo; note 2–4 e righe in fondo alla figura riscritte con le date;
    - results_for_report.md e README allineati. note_for_professor.md non toccata (nota già
      inviata, documento storico). Zip della visual analytics non ricostruito: i suoi 5 file di
      dati (tabelle di 12, 13, 14 e project panel) coincidono con il MANIFEST (MD5); è diverso
      solo sessionInfo.txt, che nello zip resta quello del 29/11 usato nella sessione del 1/12.

## Piano: lavoro comune (prima della scelta tra idea A e B)
Blocco 1: dati e benchmark del template
1. Setup e simulazione randomizzata (da riprodurre nel report).
2. 01 e 05 invariati, con i controlli sul numero di righe.
3. Descrittive del rapporto studenti/docenti: variazione tra università e nel tempo
   (figura su variazione e timing + tabella del campione).
4. Scomposizione: Δlog(S/F) = Δlog S − Δlog F, con la quota di variazione dovuta
   agli studenti e quella dovuta ai docenti.
5. 06 con GROUP = 4, più un nostro script che aggiunge:
   - la versione con e senza effetti fissi di università;
   - la versione senza e con controllo sui costi (effetto totale vs a risorse fisse).
6. Testi:
   - DAG (reputazione → studenti e ricerca);
   - sezione dati (metadata, unità, mancanti, date);
   - collegamento con la systematic review;
   - richiesta di dati.

Blocco 2: frontiera "solo ricerca" (tronco comune di A e B)
7. Dataset della frontiera: input docenti + costi correnti deflazionati; output pubblicazioni Scopus.
8. Outlier con ap e ap.plot.
9. test.convexity e test.rts, per scegliere tra DEA e FDH e i rendimenti di scala.
10. Punteggi di efficienza orientati all'output, con intervalli via dea.subsample (seed fissato).
11. Grafico dell'efficienza "solo ricerca" contro il carico didattico.
12. SFA di 06 (NHN e NHN_Z) come gemelli parametrici.

Poi, scelta ancora da fare con il gruppo:
- Idea A, didattica come output:
  - frontiera congiunta con output pubblicazioni + laureati;
  - guardare CHI guadagna efficienza: a campione e ipotesi invariati, aggiungere un output
    può alzare meccanicamente 1/Farrell (ridurre il fattore Farrell), non necessariamente per tutti.
- Idea B, didattica come condizione Z:
  - efficienza condizionata calcolata con dea/fdh/orderm limitando il riferimento (XREF/YREF)
    agli atenei con Z vicino (correzione del 23 novembre 2026: in FEAR cdea/cfdh NON sono
    stimatori condizionati ma DEA/FDH con rendimenti costanti. Aggiornamento del 28 novembre
    2026: FEAR 5.0 non ha funzioni documentate per l'efficienza condizionata, ma ha funzioni
    interne senza help: dea.cond (coincide con dea + XREF/YREF sulla finestra), fdh.cond (fa
    chiudere R) e bw.condeff (altera la memoria di R e dà sempre lo stesso h): le ultime due
    non vanno mai usate. test.sep.cont(.fast) con NSPLIT = 1 non ottimizza la bandwidth;
    con NSPLIT > 1 funziona sui dati simulati);
  - test.sep.cont.fast e grafico del rapporto condizionata/non condizionata;
  - versione snella descritta nel punto (f): nessuna griglia order-m, cross-validation o
    test.means aggiuntivo. Stimatore e interpretazione da verificare dopo la scelta del campione.

Da ricordare nel report:
- l'efficienza condizionata non misura la qualità complessiva dell'università;
- le collocazioni SFA sono specificazioni mantenute, non una scomposizione identificata
  di un effetto causale;
- i 3 atenei umanistici restano nel campione principale; R7 (senza di loro: FDH, 37% efficienti,
  Spearman 0.83) va in evidenza come limite di misura (copertura Scopus delle monografie in
  italiano), con la verifica di copertura nella richiesta di dati;
- 14 è una versione semplificata e descrittiva (finestra uniforme, bandwidth globale); le
  misure condizionali complete (bandwidth condizionali dai dati, kernel lisci, inferenza sul
  rapporto) si citano come estensione futura, su indicazione della prof (28/11).

## Standard del report (booklet)
Report breve in inglese + script che gira da una sessione R pulita, con:
- un DAG;
- una figura su variazione o timing;
- una tabella del campione;
- una tabella dei risultati.

Sei punti da coprire:
1. intervento, confronto, outcome, orizzonte, popolazione; effetto totale vs a risorse fisse;
2. metadata, unità, mancanti, date;
3. DAG;
4. benchmark trasparente con diagnostiche della frontiera;
5. variazione che identifica l'effetto, oppure una richiesta di dati;
6. riproduzione della simulazione randomizzata.
La significatività statistica non è richiesta.

Benchmark dell'anno scorso (progetto di Rita), errori da evitare:
- punteggi normalizzati min-max usati come input e output;
- "test" ridotti a un confronto tra DEA e FDH.
Noi usiamo risorse vere e test formali.

## Stato del lavoro (aggiornato al 1 dicembre 2026)
- Ambiente: R 4.5.3 (C:\Program Files\R\R-4.5.3\bin\Rscript.exe; sul PC di Stefano c'è anche
  R 4.4.1 e Rscript non è nel PATH), sfa 1.2.0, FEAR 5.0.
- Fatto: run_all_g4.R, g4/07–16; data/ (deflatore NIC); report/note_for_professor.md.
  g4/14 (idea B) fatto il 28/11 prima della risposta della prof; confermato il 29/11 come
  versione semplificata e descrittiva (deviazione 15).
- 27 novembre 2026: audit in sola lettura (report/audit_2026-11-27.md).
- 28 novembre 2026: correzioni dell'audit (deviazioni 10–13) ed esecuzione completa da sessione
  pulita con RUN_SENSITIVITY = TRUE, exit code 0, tutti gli 8 controlli superati.
  sessionInfo.txt viene da questa esecuzione. Confronto con gli output precedenti: campione,
  06, colonne OLS, test .fast, punteggi, intervalli e robustezze identici. Commit fatto.
- 28 novembre 2026 (secondo passo): dottorandi nell'input lavoro della frontiera (deviazione 14),
  colonna (8) in 10, nodo PhD nel DAG; esecuzione completa da sessione pulita con
  RUN_SENSITIVITY = TRUE, exit code 0, 8 controlli superati. Commit 669f8b8.
- 28 novembre 2026 (terzo passo): controllo in sola lettura delle classifiche (diario); g4/14,
  fig_13 corretta, link in 15; esecuzione completa da sessione pulita con RUN_SENSITIVITY = TRUE,
  exit code 0, 8 controlli superati; tabelle 07–13 identiche byte per byte a prima. Commit ee54bf5.
- 29 novembre 2026: testi e note di 14 come versione semplificata e descrittiva, fig_14 e indice
  di 15 rigenerati (solo 14 rieseguito, poi --presentation-only); tabelle numeriche di 14
  identiche a ee54bf5.
- 29 novembre 2026, esecuzione finale e audit di chiusura: run_all_g4.R da sessione pulita
  (Rscript 4.5.3 --vanilla, RUN_SENSITIVITY = TRUE), exit code 0, 8 controlli superati, prima in
  1070 s e, dopo le correzioni dell'audit, di nuovo in 1000 s (sessionInfo.txt del 29/11, 02:58);
  36 tabelle identiche byte per byte tra le esecuzioni; template/ e docs/ con MD5 invariati
  (21 file). Poi solo --presentation-only per un'etichetta di fig_15_robustness. Correzioni
  dell'audit: intestazioni di g4/09–16, legenda di fig_11, etichette di fig_15_robustness,
  README (ordine degli script, durata, file di audit), deviazione 16. Codice chiuso, tranne la
  visual analytics. Commit f9d49a4; results_for_report.md commit 0b8586f.
- 29 novembre 2026, visual analytics pronta (non ancora eseguita con l'AI): va/ con notebook,
  script dello zip, zip degli input e cache di prova. Test locale in un ambiente virtuale nello
  scratchpad (altair 6.2.2, vl-convert 1.9.0): modalità test_fixture e replay passate dall'inizio
  alla fine, 7 PNG di prova; messaggio chiaro se il provider colab non risponde. Trovato e
  corretto: Altair 6 riscrive i parametri di selezione dentro i layer in modo che Vega rifiuta;
  il notebook disegna la specifica così com'è scritta e verifica il disegno con vl-convert.
- 29 novembre 2026, richiesta di Filippo (deviazione 17): tabelle descrittive in 15 (profili dei
  quadranti, efficienza contro carico, correlazioni tra atenei con carico e quote 2018: valori
  uguali a quelli di Filippo), fig_14 con curve solo dove la finestra ha almeno 5 atenei, legenda
  di fig_15_robustness dai dati, nessun nome di file nelle figure, freccia reputazione -> docenti
  nel DAG. Esecuzione completa da sessione pulita con RUN_SENSITIVITY = TRUE, exit code 0, 1068 s,
  8 controlli superati (sessionInfo.txt del 29/11, 17:26); tabelle di 07–14 identiche byte per
  byte a 436e06e (table_14_curve: solo la colonna nuova). Zip della visual analytics ricostruito
  (cambiato solo sessionInfo.txt), test test_fixture passato. Risultati principali: Spearman
  efficienza-carico pooled −0,037 (p 0,62); tra atenei medicina +0,46 e umanistica −0,54
  (n = 60, p < 0,001), carico −0,08 (p 0,54): descrittivi, non effetti.
- 30 novembre 2026, prova della visual analytics in Colab con Gemini (PROVIDER "colab"): eseguita
  dall'inizio alla fine, 10 risposte vere dell'AI; export della prova in
  va/_rehearsal_2026-11-30/ (solo prova, ignorata da git, non si consegna). Correzioni (commit
  d3e15e9; solo notebook, fixture, README e diario; g4/, master, output/ e zip dei dati invariati):
  fig 3b vuota per la colonna booleana descritta all'AI come testo → colonna di testo picked e
  controllo sui punti realmente disegnati; fig 2a con lista solo degli atenei nel brush, altezza
  adattiva, legenda sotto e PNG ridisegnato con la selezione del gruppo; regola "legende sotto o
  fuori dall'area dei dati" nel prompt di sistema; frasi dell'AI con valore predefinito
  "(to classify)" e avviso prima dell'export; MD5 di ogni prompt nella cache di replay. Test
  test_fixture passato. Nella prova brush e click risultavano "typed in the form".
- 30 novembre 2026, notebook VA congelato per la consegna: cella "How to run" in inglese neutro al
  posto di "Come usarlo martedì", nessun riferimento interno (martedì, tempi, date di lavoro, frasi
  in italiano); etichette di unstable "Unstable (m < 10)" / "Stable" (legenda di fig 3c intera).
  Test test_fixture passato. Ruoli e tempi di martedì sono nel diario.
- 1 dicembre 2026, visual analytics eseguita in gruppo in Colab (PROVIDER "colab", modello
  "(default)"), export finale 15:00 UTC: contenuto di va_outputs.zip in va/, notebook con i moduli
  compilati (senza output). Tutte le frasi dell'AI classificate (View 2: frase 2 misleading, altre
  verified; View 3: tutte verified); selezioni lette dal grafico. Difetto aperto nel controllo
  finale dell'export (diario). Pipeline R e output/ invariati.
- 1 dicembre 2026, revisione finale del report (S1–S9, deviazione 18): nuove tabelle descrittive
  (table_07_simulation, table_15_inputs_outputs_by_year, table_15_university_inputs), note dati
  (dottorandi non negli iscritti, date di riferimento ANVUR), riga "Resources" in table_10, nota
  di fig_15_efficiency_vs_load, DAG con date e capacità -> costi. Esecuzione completa da sessione
  pulita con RUN_SENSITIVITY = TRUE, exit code 0, 1110 s, 8 controlli superati (sessionInfo.txt
  del 1/12, 17:50); 38 tabelle identiche byte per byte a prima, numeri di table_10 identici.
  results_for_report.md e README allineati. Repository GitHub risultato PUBBLICO: da rendere
  privato (Settings su GitHub).
- La prof il 27/11 ha chiesto i dottorandi insieme ai ricercatori. Il 28/11 (ore 23:47) ha
  risposto alla mail: si possono fare tutte le analisi, comprese quelle descrittive; per la parte
  non parametrica le misure condizionali con Z = carico didattico sarebbero più appropriate, ma i
  programmi per calcolarle non sono implementati in R, quindi suggerisce di citarle come possibile
  estensione futura. Decisione del gruppo (Stefano, 29/11): 14 resta, presentato come versione
  semplificata e descrittiva.
- Report e slide non scritti (rinviati da Stefano).
- Risultati chiave (dettagli in report/project_diary.md):
  - OLS di 06 = colonna (6) di 10: 0.011 (SE cluster 0.350): stima imprecisa, non "zero";
    variazione dell'esposizione al netto di effetti ateneo e anno: 2.6%;
  - NHN con il carico nella frontiera: deriva verso sigma_v → 0, è una diagnostica, non un
    risultato; le sue elasticità (0.70 / 0.32) non si citano;
  - NHN_Z citata = la ri-stima: 0.491 in log sigma_u, SE cluster 0.537 (p = 0.36), logLik 44.856;
    soluzione del kit 0.416 (logLik 44.742) solo per confronto. Elasticità NHN_Z: docenti 0.72
    (SE cluster 0.09), costi 0.30 (0.07), somma 1.020 (SE cluster 0.026): coerente con CRS;
  - frontiera pooled (research staff + costi deflazionati): DEA CRS (test .fast invariati),
    Farrell mediano 1.388, 4 efficienti su 183 (Foggia, Insubria, L'Aquila, Molise, tutti 2021);
    51 intervalli su 183 instabili (m < 10); bootstrap convessità (NREP 1000) p = 0.85 / 0.36;
    Spearman con la vecchia principale solo docenti (R9) 0.84; R8 (tre input) 6 efficienti;
    senza i 3 atenei umanistici (R7) → FDH (37% efficienti);
  - OLS colonna (8) = (6) + lag_log_phd: carico −0.077 (SE cluster 0.333), PhD 0.141 (0.100);
  - "più studenti a docenti fermi" (±1%): 4 casi su 120 variazioni (esatti 1, ±2% 9);
  - 14 (idea B): h principale 0.211 (bw.SJ 0.080 × √5 × 1.176), h × 0.5 = 0.106, h × 2 = 0.422;
    vicini medi 49 / 92 / 149, altri atenei medi 23 / 36 / 53; osservazioni con < 5 altri
    atenei 8 / 5 / 0 (a h: Bergamo 2021–22, L'Orientale 2021–22, Perugia Stranieri 2023);
    mediana di R 0.943 / 1.000 / 1.000; λ condizionato = 1 nel 8% / 4% / 2%. Curva a gobba
    rovesciata (R ≈ 1 al centro, cala agli estremi, più piatta con h × 2), in buona parte
    effetto di bordo; separabilità non respinta a 10/5/1%. Senza i 3 umanistici la curva è quasi
    uguale nel tratto comune, ma la coda sinistra (Z < 2.89) poggia solo su Perugia Stranieri 2023.
- Limiti da dichiarare nel report: sezione "Verifica di completezza" del diario.

## Decisioni aperte (prof e gruppo)
1. Idee A e B: chiuse.
   - Idea B (29/11, dopo la risposta della prof del 28/11): g4/14 resta come versione
     semplificata e descrittiva; le misure condizionali complete si citano come estensione futura.
   - Idea A (decisione del gruppo, 29/11): si discute solo nel testo del report, come chiede la
     card; non si stima.
2. Tre atenei umanistici: chiusa il 29/11 (decisione del gruppo, coerente con l'indicazione della
   prof del 27/11, "università umanistiche penalizzate"). Restano nel campione principale
   (DEA CRS). R7 (senza di loro: FDH, 37% efficienti) va in evidenza nel report come limite di
   misura (copertura Scopus delle monografie in italiano); la verifica di copertura va nella
   richiesta di dati. Non restano decisioni aperte sul metodo.
3. Lunghezza del report, durata e formato della presentazione del 18 dicembre.
4. Gruppo: divisione dei compiti; accesso di Filippo e Alfonso al repository GitHub
   (creato il 24 novembre 2026).

## Prossimi passi
1. Nota inviata alla prof; risposta del 28/11 registrata (Stato del lavoro, diario, nota).
2. g4/14 fatto il 28/11 e confermato il 29/11 come versione semplificata e descrittiva
   (deviazione 15). Regola di lettura citata da Badin, Daraio e Simar (2012) (dispensa, §18).
   Lo stimatore segue estimator_short di 12 (campione principale confermato il 29/11: DEA CRS).
3. Visual analytics: sessione fatta il 1/12/2026 (diario). Restano: replay del notebook
   (PROVIDER "replay") per verificare che riproduca la sessione (stesse figure, stesse selezioni);
   correzione del controllo finale dell'export (confronto con le chiavi attese; modifica al
   notebook congelato, da concordare con Stefano); commit; Sezione 5 di results_for_report.md con
   le verifiche umane; tag v1.0-report. La pipeline R non cambia.
4. Report e slide, quando Stefano lo chiede: integrare systematic review, simulazione,
   richiesta dati e limiti; R7 in evidenza come limite di misura (copertura Scopus).
5. Facoltativo: theory_QA.md per l'orale.
6. Prima della consegna: esecuzione completa di run_all_g4.R con RUN_SENSITIVITY <- TRUE da
   sessione R pulita (--presentation-only non basta). Ultima il 1/12/2026 alle 17:50, dopo la
   deviazione 18; va ripetuta solo se dopo cambia qualcosa in g4/, nel master o nei dati.
7. Rendere privato il repository GitHub (oggi pubblico).

## Diario del percorso
Spostato in report/project_diary.md (24 novembre 2026). Per ogni passo: data, cosa, perché,
risultato, problemi. Le deviazioni vanno ANCHE nel Registro deviazioni.

## Divisione dei compiti
Da definire nel gruppo (esempio: un membro il Blocco 1, un altro il Blocco 2).

## Primo compito
1. Leggi questo file, il booklet in docs/ (card del progetto 4 e standard comune) e gli script
   in template/, senza modificare nulla.
2. Controlla l'ambiente: versione di R, pacchetti sfa, readxl, sandwich, lmtest, e FEAR installato.
3. Proponi, senza creare nulla, lo schema dello script master run_all_g4.R e dei primi
   script in g4/ per il Blocco 1. Poi aspetta la conferma.
