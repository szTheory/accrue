# Changelog

## Unreleased

## [1.8.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.7.0...accrue_admin-v1.8.0) (2026-12-10)


### Features

* **252-01:** render active subscription area through production owner ([4ef4ef3](https://github.com/szTheory/accrue/commit/4ef4ef306006c6231cc6ce1a086b548e6878c435))
* **252-01:** use full Copy context for summary action names ([888daf4](https://github.com/szTheory/accrue/commit/888daf4f1f53186babe50ffef087744bb64463d0))
* **252-02:** add truthful subscription story states ([9cd5df5](https://github.com/szTheory/accrue/commit/9cd5df579a22ff9f3d5cd130a5c510d787bd1cab))
* **252-02:** implement deterministic subscription scenarios ([d3e8e02](https://github.com/szTheory/accrue/commit/d3e8e020eac57e2a2332383cb6a33177692e2634))
* **252-03:** add owned lab launcher and server identity checks ([8f2b898](https://github.com/szTheory/accrue/commit/8f2b898f3a381a8778137053e861050c1a686d1d))
* **252-03:** prove reset isolation and owned review lane ([b86105b](https://github.com/szTheory/accrue/commit/b86105b6d36baf5cff90d61e054b9c87bb9c439a))
* **252-04:** persist Cadence facts through the test Repo ([26e1148](https://github.com/szTheory/accrue/commit/26e11481691ce51e17c93a20923aa4a9300be4ed))
* **252-05:** generate compiled subscription story manifest ([9edada7](https://github.com/szTheory/accrue/commit/9edada7d3a0e5e4bdade9ce71865cf3608181f44))
* **252-05:** generate subscription caller coverage map ([c1619a2](https://github.com/szTheory/accrue/commit/c1619a2e4f394cde200ab401e897b9375356bcc4))
* **252-06:** enforce subscription story UI contracts ([2e30e3b](https://github.com/szTheory/accrue/commit/2e30e3b1aaef061e5554053f9e1605859ef54fed))
* **252-08:** run focused subscription acceptance in CI ([7cb9158](https://github.com/szTheory/accrue/commit/7cb9158be6b4f8c606677ba2ba46cc79dd26759b))
* **253-01:** generate verified collection manifest and browser proof ([0953b7b](https://github.com/szTheory/accrue/commit/0953b7b8b3620a30c71a2576da3bb45bb907ee8d))
* **253-01:** share production subscription collection with mounted storybook ([430ed36](https://github.com/szTheory/accrue/commit/430ed3626a38916285db654d12d39d7d4e365bc8))
* **253-02:** add settled subscription collection states ([dc06ca4](https://github.com/szTheory/accrue/commit/dc06ca48275cbbcd76eede1390258880f29ddd46))
* **253-03:** add subscription page snapshots ([cfc35e8](https://github.com/szTheory/accrue/commit/cfc35e87707b498c54dd38bb2f6bf53bf2f3dec1))
* **253-03:** extract shared whole subscription page ([ecbb2e2](https://github.com/szTheory/accrue/commit/ecbb2e20015a5aa2d5d00fd0cfecde1c5bcbeed8))
* **253-05:** verify responsive subscription collections ([03130f3](https://github.com/szTheory/accrue/commit/03130f3bd383d0888c7f0d479a252447ad8f1be0))
* **254-01:** measure cold, warm-preview and focused protocols and record the provisional D-24 attribution ([1a058ad](https://github.com/szTheory/accrue/commit/1a058ad1b9509d5b87cbda44ae1ac846c8cdf36d))
* **254-03:** close DEV-254-02 and record the round-2 owner decisions (KR-254-05 fix-in-phase, KR-254-06 accept-known-red) ([102344c](https://github.com/szTheory/accrue/commit/102344c25546c6650690c0905a73fbf9c75052e4))
* **254-03:** record the first CI-runner observations and the DEV-254-02 triage ([dfd682a](https://github.com/szTheory/accrue/commit/dfd682a68e5398d6c09ca1d609ffdec218cbd16c))
* **254-04:** compile the curation ledger, its guide section and fail-closed verifier ([2dfdbb4](https://github.com/szTheory/accrue/commit/2dfdbb461c723824760f3f98bf6f0e3933ff5b38))
* **254-04:** derive the pinned Phase 252 browser counts from the curation ledger ([0c12bf9](https://github.com/szTheory/accrue/commit/0c12bf99e4c14799e58d5148901c77527c3cc173))
* **254-04:** reclassify braintree_pruned and dunning_active with recorded claim drift ([5a3b1ad](https://github.com/szTheory/accrue/commit/5a3b1ad6575b3f4fa4dadeffa30d875400d652c1))
* **254-05:** add the side-effect-free per-case result ledger ([025ebf8](https://github.com/szTheory/accrue/commit/025ebf86fb3d90157007b97e91c9b0caff7cb74e))
* **254-05:** refuse reset, seed and phase240 mutators in the admin-review lane ([cd98f55](https://github.com/szTheory/accrue/commit/cd98f551fc487d92bf6066bc2c4c0f3b2c00e5fc))
* **254-05:** write composition results per case and reconcile in a dependent project ([5c6d1f2](https://github.com/szTheory/accrue/commit/5c6d1f2a7ce9e4e73a48727e9f3e8241fa3ba230))
* **254-06:** merge action_menu provider_pruned and correct stale caller rows ([026abfb](https://github.com/szTheory/accrue/commit/026abfb2b3ec406188d70c59c9f175c0b88eb413))
* **254-06:** retire subscription_detail populated as a commit-anchored duplicate ([1325da6](https://github.com/szTheory/accrue/commit/1325da6a6082e48788f6e9df607726dec1469d9f))
* **254-07:** per-case depends_on in both compiled manifests, constrained to source_digests ([a7e5169](https://github.com/szTheory/accrue/commit/a7e51697db6c7622ff7f372778d5d98077916325))
* **254-07:** shared cell universe, tracked selection projection and fail-closed selector ([763a7ba](https://github.com/szTheory/accrue/commit/763a7baa5cd78abb46c9cddee27afa6f0bf06450))
* **254-08:** the composition lane executes exactly the reported selection ([77bd42f](https://github.com/szTheory/accrue/commit/77bd42fe9593448d2c23ae724888fafb9f0eb57c))
* **254-09:** append the recurring budget check to the required owner and restamp the budget digest ([237816b](https://github.com/szTheory/accrue/commit/237816b3bd4de141a17b0f66f111a71739e2e5d2))
* **254-09:** freeze the recurring budget from three first-attempt ubuntu runs; resolve D-24 and close DEV-254-01 ([4bf8e42](https://github.com/szTheory/accrue/commit/4bf8e4269db2934427a4b46bd42246c8dc0aea99))
* **254-10:** recompose storybook.css deterministically and fail CI when it drifts from accrue_admin.css ([0af17ff](https://github.com/szTheory/accrue/commit/0af17ff1385c544800334fedd715fc08d10c8d1c))
* **254-11:** all-severity axe in every composition cell, matched against a narrow disposition register ([91370aa](https://github.com/szTheory/accrue/commit/91370aa2bdc26dc26a58086d4515af4a3c40e9c3))
* **254-11:** alpha-correct contrast and the D-28 deep probes, each proved able to fail ([48ccfaf](https://github.com/szTheory/accrue/commit/48ccfaf7e9afa90db94157a75182d63b87aea323))
* **254-11:** route the keyboard journey's focus-restore defects through the register ([1350cae](https://github.com/szTheory/accrue/commit/1350caefa816d38eac44de38ec6d9853a821bfb9))
* **254-12:** GREEN for the D-34 spacing, label and heading corrections and the routed CSS accessibility fixes ([f3d7011](https://github.com/szTheory/accrue/commit/f3d70112faaea32f383ab05b1cd97e181810c41e))
* **254-13:** GREEN for the DR-254-05 result link label and href owners, admitted to the Phase 253 aggregate ([b93b579](https://github.com/szTheory/accrue/commit/b93b57971534945049a5b8fefe726350a3a99b02))
* **254-14:** deterministic subscription visual cases in the visual-desktop owner ([00a28c1](https://github.com/szTheory/accrue/commit/00a28c11e91bc75c62231031c324c2d72567e7f6))
* **254-14:** harden the mint workflow and replace the Phase 211 text-regex fact check with a geometry check ([fffc6b4](https://github.com/szTheory/accrue/commit/fffc6b407e0f1dd3113ddd80c5fd01866a1b48dd))
* **254-14:** identity manifest and manifest-backed baseline set guard ([708249c](https://github.com/szTheory/accrue/commit/708249c9d53117db5f49bf76227aede8b71772df))
* **254-15:** design review confirmed from the committed captures; visual cost, cell budget and escalation recorded ([87bc1cf](https://github.com/szTheory/accrue/commit/87bc1cf9fac986790ace741d458e3f3fd44d77b2))
* **254:** add synthetic adopter briefs ([f5161cb](https://github.com/szTheory/accrue/commit/f5161cb20a3e47186bccaf06490954b3126b01b9))
* **254:** rank next UI job candidates ([614701e](https://github.com/szTheory/accrue/commit/614701e09c0bf444a6a2500e4ad7dcbab834bca0))
* **254:** seed curation map from live routes ([cbb4fdc](https://github.com/szTheory/accrue/commit/cbb4fdc6f8ce91075e8e36897b9fffba5c8eab39))
* **256-01:** resolve opted-in Admin identity at mounted root ([bf0e34b](https://github.com/szTheory/accrue/commit/bf0e34bd9ecc0c1d5ab8907d12106d0c469900d9))
* **256-02:** pass attention counts to Recent Activity shell ([8fde205](https://github.com/szTheory/accrue/commit/8fde20519617b068580a5380beb72ed6152bd467))
* **256-02:** reorder Customer billing navigation ([44cb40d](https://github.com/szTheory/accrue/commit/44cb40d9c0602dcb6eb59728a6629b9890e3ac17))
* **256-03:** render themed profile marks in admin shell ([06cb3e4](https://github.com/szTheory/accrue/commit/06cb3e4ba042f90ec457bbc653d39a05a3e6e16c))
* **256-03:** serve mounted profile symbol assets ([cf3c0a0](https://github.com/szTheory/accrue/commit/cf3c0a00709bd984f0b64c92a933c776724f0330))
* **256-04:** apply Besley to Admin titles ([9a078b6](https://github.com/szTheory/accrue/commit/9a078b631db6458e2bb738fea83eb59acd9d46a4))
* **256-04:** apply IBM Plex Mono to Admin numeric roles ([42f4a61](https://github.com/szTheory/accrue/commit/42f4a61a7e0260b1cd5bfd0204a05e33791a8e39))
* **256-04:** package Public Sans for the Admin profile ([3ea53dc](https://github.com/szTheory/accrue/commit/3ea53dcf8ac42f1d42806f835d8081c1b4a233e5))
* **256-05:** apply scoped Admin profile palette ([b07a1a6](https://github.com/szTheory/accrue/commit/b07a1a6dc372c0c6808541c9f63962864751516e))
* **256-06:** verify served Accrue admin profile ([87edb82](https://github.com/szTheory/accrue/commit/87edb8218c3d3a8ad216f2e03eae1e1707bcd59b))
* **256.1-01:** add subscription investigation catalog ([1a9b981](https://github.com/szTheory/accrue/commit/1a9b981d609d5364e14d328594c5674f133017e6))
* **256.1-02:** add customer billing catalog stories ([e82a525](https://github.com/szTheory/accrue/commit/e82a5259b7b080ed74da8a1b9d9d91e55e597385))
* **256.1-02:** complete investigation states and return context ([ed5160d](https://github.com/szTheory/accrue/commit/ed5160d81ae936112705627018843ec82af1f618))
* **256.1-03:** complete invoice and payment state stories ([fcac76a](https://github.com/szTheory/accrue/commit/fcac76ad7e81d3145148164400763558460c9740))
* **256.1-03:** render invoice investigation catalog ([aba0308](https://github.com/szTheory/accrue/commit/aba0308d53faf5bc0603c345c95430d04383ea78))
* **256.1-04:** add coupon catalog stories ([c3a5c66](https://github.com/szTheory/accrue/commit/c3a5c6674293298d3ef80581cb0f3ee25ac022dc))
* **256.1-04:** complete promotion-code catalog stories ([9c2653d](https://github.com/szTheory/accrue/commit/9c2653d369beb507b1057e1a5777346f51302c0c))
* **256.1-05:** add connected account investigation stories ([6d83193](https://github.com/szTheory/accrue/commit/6d831937d7fd10b76e56c2414eca2bcb692c88d7))
* **256.1-05:** complete connected account state coverage ([7b6b930](https://github.com/szTheory/accrue/commit/7b6b93012405f9e000ca31ca002eeaa7dff03a11))
* **256.1-06:** complete webhook delivery stories ([0eebd01](https://github.com/szTheory/accrue/commit/0eebd01cff904468f3e05e203ac8751f0c31d079))
* **256.1-06:** expose event investigation stories ([a478376](https://github.com/szTheory/accrue/commit/a4783768d587f61ed2c9e11e1a9b8fb17ce58875))
* **256.1-07:** add recovery analytics catalog stories ([4959853](https://github.com/szTheory/accrue/commit/4959853e6a38a7901fdadf070c4b0d3468d38e28))
* **256.1-07:** cover recovery source states and flow context ([c100606](https://github.com/szTheory/accrue/commit/c10060660257ec772074b59944981a9ddf0237e2))
* **256.1-08:** complete development tool catalog stories ([2ed96e3](https://github.com/szTheory/accrue/commit/2ed96e345bf030835ee66867a8acd45a6e31b75c))
* **256.1-08:** render activity and clock catalog stories ([630836a](https://github.com/szTheory/accrue/commit/630836ac1ba76771838eb43feacbbe613606673e))
* **256.1-09:** reconcile Admin catalog sources and flows ([2655564](https://github.com/szTheory/accrue/commit/2655564dd8d852d52ab24bd4c45b2dcde33b78ef))
* **256.1-13:** add bounded catalog evidence capture controls ([5a5a220](https://github.com/szTheory/accrue/commit/5a5a220171f2a1f52097b7f02e2b7c3f85351e6b))
* **256.1-14:** add guarded admin-test catalog browser lane ([23754ad](https://github.com/szTheory/accrue/commit/23754adadc9344a987a94ed8f6be79172a3d0bc7))
* **256.1-14:** bind catalog to canonical browser sources ([9f7a6d9](https://github.com/szTheory/accrue/commit/9f7a6d9880fb88fea5d41866a247223d86f4812c))
* **256.1-16:** implement guarded source-bound sample capture ([26a6972](https://github.com/szTheory/accrue/commit/26a697247c4906e884148d9ae8ce4cd9e59d8a93))
* **256.1-17:** allow the exact Plan 17 catalog destination ([7d9f337](https://github.com/szTheory/accrue/commit/7d9f337e139d7a7d7c7b6361240338163eaefac2))
* **256.1-20:** preserve complete Axe findings ([ad7a9fd](https://github.com/szTheory/accrue/commit/ad7a9fd5cde00b9ac7488d92b640137383316a9d))
* **257-01:** share customer-first investigation page ([6efd951](https://github.com/szTheory/accrue/commit/6efd951faf5d2617ff12bf133ac4b99885bdc64f))
* **257-02:** distinguish subscription action outcomes ([00499d6](https://github.com/szTheory/accrue/commit/00499d6974c0dbcfa43be9d7bd1b6313077c69a4))
* **257-02:** order subscription identity and evidence ([94322bc](https://github.com/szTheory/accrue/commit/94322bc3dedd54b6f77751b12368ec499724f713))
* **257-05:** responsive investigation proof ([ff9c46c](https://github.com/szTheory/accrue/commit/ff9c46c931e0d104d96085cf9492cccb0ae1cea3))
* **257-08:** capture owner identity limits in static stories ([ebeee09](https://github.com/szTheory/accrue/commit/ebeee09efd4d6eb4c4e787636ad77695b190dafc))
* **257-08:** lead customer and subscription detail answers ([87575f0](https://github.com/szTheory/accrue/commit/87575f0742b2cc128ed19accfe7b9a7b267d3ff2))
* **257.1-01:** capture independently reviewed customer billing pilot ([e33e1fb](https://github.com/szTheory/accrue/commit/e33e1fb19ecc9c8b4786182e776a6c41d1db26b5))
* **257.1-01:** record mounted cancellation review proof ([93a28ea](https://github.com/szTheory/accrue/commit/93a28ea5705b8005edeb60bf99e34449afb2be00))
* **257.1-02:** complete customer subscription design review ([14956fc](https://github.com/szTheory/accrue/commit/14956fc7ee314cba76609a92ed930f0c2a581b43))
* **257.10-01:** align coupon story with stored records ([2e08983](https://github.com/szTheory/accrue/commit/2e08983ab35fccd7873aa7e9951a459af484bd57))
* **257.10-01:** keep coupon terms truthful ([cb830a1](https://github.com/szTheory/accrue/commit/cb830a1650154582ff4cd9776049110133f2c7c3))
* **257.10-02:** distinguish promotion code evidence ([fb5df7c](https://github.com/szTheory/accrue/commit/fb5df7c4139b57990952c9d1c69ddd330678713c))
* **257.10-02:** verify promotion code collection parents ([e8de0c6](https://github.com/szTheory/accrue/commit/e8de0c639ac826e2afceb839003f8eb8bf7be716))
* **257.10-03:** recover coupon and promotion-code summary reads ([1fe4078](https://github.com/szTheory/accrue/commit/1fe4078b9ef35e6077f2add38645b0dff58de88e))
* **257.11-02:** render coherent Riverside investigation ([3399c80](https://github.com/szTheory/accrue/commit/3399c80e2a26c9c1f9dd8a3af1536285749084e0))
* **257.11-02:** return to scoped Riverside subscriptions ([de03e7a](https://github.com/szTheory/accrue/commit/de03e7a96143fbb9446d4e2c10109c399ec802ce))
* **257.12-02:** render static payment previews ([6d4b575](https://github.com/szTheory/accrue/commit/6d4b575f9418d1aff3f419cb73478c4efeee59cb))
* **257.12-02:** use plausible payment provider IDs ([ca19a70](https://github.com/szTheory/accrue/commit/ca19a70acd9b0cc6d48a1382bc0ac88ddb1e381b))
* **257.12-03:** display matched Connect organization names ([e9b47ae](https://github.com/szTheory/accrue/commit/e9b47ae21a1587eec6f8bd0ac900208b0d614660))
* **257.13-01:** align scoped payment identity ([ca22484](https://github.com/szTheory/accrue/commit/ca22484c883537d0d14d4ed3a5b07601e39f1f08))
* **257.13-02:** correct shared payment detail hierarchy ([3136a13](https://github.com/szTheory/accrue/commit/3136a135737a52e05fd5080d0847b2585a2aad48))
* **257.13-02:** order payment results after evidence ([679b53a](https://github.com/szTheory/accrue/commit/679b53a0ce458e31bee53665d1fd3eb2b23fa919))
* **257.13-03:** render invoice reconciliation evidence ([3309c0d](https://github.com/szTheory/accrue/commit/3309c0de2eea38c01943772aae6487d59d2c6461))
* **257.2-01:** complete payment refund outcomes ([d95caed](https://github.com/szTheory/accrue/commit/d95caed0bfa9d046e665fde5a29de94db1355d9a))
* **257.2-01:** show refund outcomes by returned status ([d828bf8](https://github.com/szTheory/accrue/commit/d828bf87b80c630b10de46d13023d57ce879c76b))
* **257.3-02:** stabilize shared Subscription toolbar ([94b8950](https://github.com/szTheory/accrue/commit/94b895039eaf2e193c480aa7d8f23dace1292965))
* **257.3-02:** synchronize Subscription preset history ([78669fa](https://github.com/szTheory/accrue/commit/78669fa607cfed6397b70a77b61af82c1f9a0e56))
* **257.3-03:** stabilize Connect filters and presets ([66e570e](https://github.com/szTheory/accrue/commit/66e570e1889f5a2b6705ae515f38690acbeb7f9a))
* **257.3-03:** stabilize Webhooks presets and filters ([abd3277](https://github.com/szTheory/accrue/commit/abd32779186fc2666dc8b18e569453a3418d5d53))
* **257.3-04:** preserve Invoice filter history intent ([3bcfe06](https://github.com/szTheory/accrue/commit/3bcfe061bf48728c6ea858a5916c883bb41fbbfe))
* **257.3-04:** preserve Payment filter history intent ([a000742](https://github.com/szTheory/accrue/commit/a000742d6ec7bbc3a7cec39b07efb5f57779d6a4))
* **257.3-05:** preserve Coupon filter history intent ([17c3b7d](https://github.com/szTheory/accrue/commit/17c3b7d59ff046eaa2427b4e9d56473b7a724d44))
* **257.3-05:** preserve Event filter history ([db7cc4e](https://github.com/szTheory/accrue/commit/db7cc4e4f9f0328689aaa225dd94fd56bcb094c6))
* **257.3-05:** preserve Promotion code filter history ([f7755cd](https://github.com/szTheory/accrue/commit/f7755cd0cec9af99e6af8ec4dca64b58d8ed4bfc))
* **257.4-01:** complete Webhook identity tracer ([f5d0d82](https://github.com/szTheory/accrue/commit/f5d0d82ab0f7e0034cb4c78a605c61e6818fc1b3))
* **257.4-01:** protect clipboard result lifecycle ([bcd909a](https://github.com/szTheory/accrue/commit/bcd909ae774bd3013cb7375f252984103661f373))
* **257.4-02:** clarify customer identity and copy kind ([99a016d](https://github.com/szTheory/accrue/commit/99a016d4cf391ab4121c0edf717c261178f2ace2))
* **257.4-02:** clarify subscription destinations and ID kind ([0cbdef1](https://github.com/szTheory/accrue/commit/0cbdef1d42dff46d027cf8f950ea7275ba0f5738))
* **257.5-01:** announce resolved filter result counts ([f8ba733](https://github.com/szTheory/accrue/commit/f8ba733959d92e6c8264c961dda5af5b96f3acbb))
* **257.5-01:** resolve subscription collection summaries and retries ([fddcc44](https://github.com/szTheory/accrue/commit/fddcc4462972cabb54ac1fdbff6e6e72fec96dec))
* **257.5-02:** align invoice navigation label ([6a0e04a](https://github.com/szTheory/accrue/commit/6a0e04aab9a006733377b78fc01783eb9788011a))
* **257.5-02:** remove mismatched invoice nav badge ([4f479f5](https://github.com/szTheory/accrue/commit/4f479f5f58a63ec34e02be906a9ab33292417f2c))
* **257.5-03:** hide unresolved customer result count ([becf730](https://github.com/szTheory/accrue/commit/becf7306f5eb1800db31ba68b61ddd87e55066d8))
* **257.5-03:** use resolved invoice result counts ([faf5f49](https://github.com/szTheory/accrue/commit/faf5f49d441607c9571ed9032149b420a50955c6))
* **257.5-03:** use resolved payment result counts ([8aef4c6](https://github.com/szTheory/accrue/commit/8aef4c6b78e43d6897228e508f4bca276f24ac9b))
* **257.5-04:** use resolved Event result counts ([4c2778c](https://github.com/szTheory/accrue/commit/4c2778cc6a36cd17dc6623505663a86a4d05d7dd))
* **257.5-04:** use resolved Webhook result counts ([f4a4cb8](https://github.com/szTheory/accrue/commit/f4a4cb81d549f9beafcaf7d9f60f942c0169cf55))
* **257.5-05:** clarify promotion-code catalog and result summaries ([af192b0](https://github.com/szTheory/accrue/commit/af192b03c56dfcc61742f160e3bede92b8392159))
* **257.5-05:** label promotion detail facts and parent context ([fb8604b](https://github.com/szTheory/accrue/commit/fb8604b644422c089c4a581b813536bf452b95a6))
* **257.5-05:** label promotion detail facts and parent context ([dcaa0b5](https://github.com/szTheory/accrue/commit/dcaa0b5ac59c0b0607cded42350e92118b17036e))
* **257.5-05:** separate coupon catalog totals from results ([a95526f](https://github.com/szTheory/accrue/commit/a95526f5d07a1c9d20aa551e0c4e815ed76b0b13))
* **257.5-06:** clarify Connect scope and result states ([937aae0](https://github.com/szTheory/accrue/commit/937aae01c0058ebb13249d0cc167506549a3d95c))
* **257.6-01:** make recovery queue feedback truthful ([5f8d759](https://github.com/szTheory/accrue/commit/5f8d759d0e125f82a5dda2d7b18298344e2f3c4e))
* **257.6-01:** separate live queue from recorded outcomes ([66adc52](https://github.com/szTheory/accrue/commit/66adc52087a55d3147e9d25b2f13f3060dcc577e))
* **257.6-04:** add coherent quiet recovery queue story ([a9d6b29](https://github.com/szTheory/accrue/commit/a9d6b29bb9a867f394f486f556776334ea42bec7))
* **257.7-01:** add scoped dashboard event returns ([2e88f11](https://github.com/szTheory/accrue/commit/2e88f11f251e61af539f829619a5274a967e7ee7))
* **257.7-01:** clarify dashboard activity evidence ([f3cce73](https://github.com/szTheory/accrue/commit/f3cce73a863c87e6deac9c9f1328c2cc55972c2b))
* **257.7-01:** record matched activity pilot evidence ([ee11d89](https://github.com/szTheory/accrue/commit/ee11d897a7a5b57b4a75e356b294d849056ddc7d))
* **257.7-02:** distinguish Audit Events navigation ([57f0ddf](https://github.com/szTheory/accrue/commit/57f0ddf1eae9aa00d53bc0b2cf003e7f5b611576))
* **257.7-02:** preserve actor evidence and scoped returns ([76eff18](https://github.com/szTheory/accrue/commit/76eff18467c564bf12513adfb95dc8cf616c0302))
* **257.7-03:** share recorded activity across flow steps ([c7f34fd](https://github.com/szTheory/accrue/commit/c7f34fd7d5c3021b1ba0247b1d7eff7704a50f4b))
* **257.8-01:** present distinct webhook event and delivery IDs ([27b88d3](https://github.com/szTheory/accrue/commit/27b88d33e42b94cfee0faf82675aae95610f2876))
* **257.8-02:** present ordered webhook recovery flow ([cd93a02](https://github.com/szTheory/accrue/commit/cd93a026d497d6fba36c5162022f21c2ba3082d8))
* **257.9-01:** clarify Connect observation meanings ([9cea801](https://github.com/szTheory/accrue/commit/9cea801b2bf343a2aab42c1f87567cf5bd26d4b1))
* **257.9-01:** make Connect evidence boundaries explicit ([28c563c](https://github.com/szTheory/accrue/commit/28c563c9e7955235de51450b2586a42cf125d119))
* **257.9-02:** clarify Connect lens and collection columns ([b2dd717](https://github.com/szTheory/accrue/commit/b2dd717f96024ed2d85812b70cc266659e3c076e))
* **257.9-02:** isolate Connect Storybook scenarios ([aaaa826](https://github.com/szTheory/accrue/commit/aaaa8261db2aef43d2c95911e2130fb74cacaf0b))
* **257.9-02:** wire Connect read failure recovery ([6850a1a](https://github.com/szTheory/accrue/commit/6850a1a4b903aca1ea6d9e3454ad6f9b117db6a7))
* **262-01:** preserve Event detail billing return context ([bfd50e4](https://github.com/szTheory/accrue/commit/bfd50e4ee13ae55e4afc68d4b61a9ce417d1cb72))
* **262-01:** preserve filtered billing Subject return ([ec44dfa](https://github.com/szTheory/accrue/commit/ec44dfab84188e10d91ccc2b7812ccd1967f1651))
* **262-02:** render canonical invoice handoff in Audit Events stories ([43e7475](https://github.com/szTheory/accrue/commit/43e747508fc9077f0726645ff754958528cdd556))
* **263-01:** add static payment refund navigation ([f06ecbf](https://github.com/szTheory/accrue/commit/f06ecbf56d94a98adf1d805ae2f6e88ec5c968cd))
* **263-01:** connect refund journey stages ([7c2bf0c](https://github.com/szTheory/accrue/commit/7c2bf0ce233af8773c0eaade7daca6e3c4db0b61))
* **263-02:** explain unavailable refund states ([421e8f9](https://github.com/szTheory/accrue/commit/421e8f9f7c198a6fe86bc17a89073d1f5d095f2c))
* **263-02:** expose refund states in selectors ([c025bd5](https://github.com/szTheory/accrue/commit/c025bd52032c300b4e061081993bf87ea2724b8d))
* **263-03:** verify refund flow branches ([dd90278](https://github.com/szTheory/accrue/commit/dd9027868f3b5f132065f364dd9f83ba8ecb7077))
* **264-01:** add inert unavailable Event branch ([44c177b](https://github.com/szTheory/accrue/commit/44c177b3557a29e53bf96a05191d6d1d55c56f42))
* **264-01:** compose Activity event and invoice handoffs ([7f496d7](https://github.com/szTheory/accrue/commit/7f496d77612e4fed0393f7652eb5e0b1ca7fd421))
* **264-02:** complete invoice investigation flow ([129d39f](https://github.com/szTheory/accrue/commit/129d39f138e268a39fa594d0df9c4b3c8ee33c37))
* **265-02:** namespace shared shell IDs for specimens ([bee3f82](https://github.com/szTheory/accrue/commit/bee3f8295332a789505aa30cd3522d16b2220186))
* **265:** complete shared roles and evidence ([be69337](https://github.com/szTheory/accrue/commit/be69337ac52096fb39da0641d57ba7018a49b5ff))
* **admin:** add unconfirmed subscription story ([79fb6a1](https://github.com/szTheory/accrue/commit/79fb6a14f1888e1df65a18a1a80ec9c4c67be056))
* **admin:** improve payment and refund investigation ([5d1db74](https://github.com/szTheory/accrue/commit/5d1db74d7d393563a008dc78bab2eec98a8fa0c6))
* **admin:** refine Audit Events filters and catalog their controls ([94ea225](https://github.com/szTheory/accrue/commit/94ea225e3d4596ceba88bd39d342277315581d25))
* **admin:** refine Storybook review and customer list experience ([ceaf214](https://github.com/szTheory/accrue/commit/ceaf2141370cef6273a150e8e04a3db33edc5ccf))
* **admin:** refine walkthroughs and billing navigation ([4c6e7ea](https://github.com/szTheory/accrue/commit/4c6e7eae745e50d8bc99fe9ddf16f2c421e948ed))
* **admin:** share payment investigation page ([d5c1c5d](https://github.com/szTheory/accrue/commit/d5c1c5d12a3ca6bbb0a589d69052db55eaec7f94))
* deliver v1.69 Admin and Cadence work ([cb45289](https://github.com/szTheory/accrue/commit/cb45289bf6a2eff1ffed0d0c345e133ac3f3490f))
* **storybook:** cover customer payment boundaries ([9f5cc2d](https://github.com/szTheory/accrue/commit/9f5cc2d86ff4ac906b92d3432e8d50a7bb0ad831))
* **storybook:** explain and link each billing walkthrough step ([043049a](https://github.com/szTheory/accrue/commit/043049a5945a798f8bb5b815ab3eee114ebd7918))
* **storybook:** show production Admin page headers ([70bdd85](https://github.com/szTheory/accrue/commit/70bdd851588c77765eecb93bada99281f5852a3b))


### Bug Fixes

* **252-03:** wait for E2E bootstrap readiness ([3f9e488](https://github.com/szTheory/accrue/commit/3f9e488d3ae63aac477d902ec03c9258ecd7dc77))
* **252:** CR-01 bind Storybook light accent ([fa68055](https://github.com/szTheory/accrue/commit/fa68055fd629f27ce5f74f0ce301d97f73a65f79))
* **252:** CR-01 capture canonical route viewports ([66ebb28](https://github.com/szTheory/accrue/commit/66ebb28c6268d01894f7513aac558cd45c7d40b7))
* **252:** CR-01 capture declared variation previews ([651514e](https://github.com/szTheory/accrue/commit/651514e2b78abeb5aff14eab2be562118a7be604))
* **252:** CR-01 capture direct story surfaces ([6ff315b](https://github.com/szTheory/accrue/commit/6ff315b1b961f97fcfb591f5a60f231f1b483182))
* **252:** CR-01 preserve 12px summary label token ([82aebea](https://github.com/szTheory/accrue/commit/82aebea07f3a743cd03d408c3180a7c7146ba3dc))
* **252:** CR-01 render Storybook with production tokens ([6af9110](https://github.com/szTheory/accrue/commit/6af911067036a9584bacbcf3c2c4b479c36bd019))
* **252:** CR-01 scroll owning preview container ([e33ecc3](https://github.com/szTheory/accrue/commit/e33ecc3dc6d3fd9ac9844ca468c08279c4e2643f))
* **252:** CR-01 show complete mobile variation rows ([3bd16d5](https://github.com/szTheory/accrue/commit/3bd16d572f566018b1fec59299058d720e286a7a))
* **252:** CR-02 always run manifest bootstrap assertion ([30c4b88](https://github.com/szTheory/accrue/commit/30c4b889f9961d5eaf4b05933d985f6860f5f1be))
* **252:** CR-02 include ExUnit module identity ([8c0c85c](https://github.com/szTheory/accrue/commit/8c0c85c42fbaf4d83b0c0f84f42337f8ad4ba939))
* **252:** CR-02 require executed test evidence ([154b71c](https://github.com/szTheory/accrue/commit/154b71c6019cb303afdccd76e78c8d842d1ec4d8))
* **253-04:** preserve active scope on missing detail ([19e0302](https://github.com/szTheory/accrue/commit/19e030292d19f4e45c5bdb03b9fcb54d2b6fa989))
* **253-05:** render whole-page scenarios through Storybook ([6d2932e](https://github.com/szTheory/accrue/commit/6d2932e57cc845c504716d19345b6c87ec039d4f))
* **253:** CR-01 hash the whole-page renderer ([40ba8d4](https://github.com/szTheory/accrue/commit/40ba8d44e3747996d310cc1d15d3b06db929a0c9))
* **253:** CR-02 bind browser cells to exact cases ([4d44d64](https://github.com/szTheory/accrue/commit/4d44d6471a8e12a3fd23de355d36117f411224b5))
* **253:** retain generated composition guide evidence ([811ab98](https://github.com/szTheory/accrue/commit/811ab98da378daf9ff50d1dc9cf9a9e62fe4ce50))
* **254-02:** default Playwright projects stop loading launcher-owned lab specs ([e6c28a8](https://github.com/szTheory/accrue/commit/e6c28a8d1ad3de994eb22165392d096e7b0a9088))
* **254-03:** accept a private-range PostgreSQL server address on hosted CI only (KR-254-05) ([c2d150f](https://github.com/szTheory/accrue/commit/c2d150f5752015aab2abdea4841840d068404ed7))
* **254-03:** accept the CI private-range address in the scenario-repo identity assert, not equality with the lab value (KR-254-05) ([a650f91](https://github.com/szTheory/accrue/commit/a650f91985fbbd049ecbd87c951a25e8ec8c481f))
* **254-03:** carry the CI private-range server address through the remaining two identity checks (KR-254-05) ([f5b807b](https://github.com/szTheory/accrue/commit/f5b807b0549b2df104eb11ffc074421af7daaced))
* **254-03:** clear the six dialyzer warnings in the Phase 252/253 Storybook support modules ([2bc94df](https://github.com/szTheory/accrue/commit/2bc94df7af921cee28abd3ff08b92d0b43182d57))
* **254-03:** drop the unused SubscriptionProjection alias that fails mix test --warnings-as-errors ([70421fe](https://github.com/szTheory/accrue/commit/70421fe36c890058516e7f43a267acc6b6dcd9f4))
* **254-03:** format the accrue_admin files the Release gate format step rejected ([334b401](https://github.com/szTheory/accrue/commit/334b4019cc7b74c36438d8060412f13c08dd28d7))
* **254-03:** give the overlay popover shell dialog semantics instead of role=menu (KR-254-02, KR-254-03) ([6d2c18d](https://github.com/szTheory/accrue/commit/6d2c18d429c452800093af5aee0b6d3644568973))
* **254-03:** keep lane-owned subscription tests out of default admin discovery and refresh stale summary-list assertions ([c1e5c64](https://github.com/szTheory/accrue/commit/c1e5c647fcedd54ec119904dc91fb5c7e84c81c9))
* **254-03:** keep the subtree-dark selector pair that PackageDocsVerifierTest anchors on ([38e82a5](https://github.com/szTheory/accrue/commit/38e82a5ac006bb3bfa1d6a80b48c459c68f683e0))
* **254-03:** measure the dropdown panel without the in-flight transform (KR-254-04) ([cd173dc](https://github.com/szTheory/accrue/commit/cd173dcd54781f07f17ff060b5b227075a3ed041))
* **254-03:** pin the scenario-repo connection to the lab-validated server address (KR-254-05) ([72e4123](https://github.com/szTheory/accrue/commit/72e412398b7819a2345d84b2435f709a3a73ece6))
* **254-03:** record the Storybook page render/1 return shape in the dialyzer ignore list ([0cc184c](https://github.com/szTheory/accrue/commit/0cc184c918ee19ae6ca19a878a86a8b82edfd226))
* **254-03:** restore the FND-01 and FND-05 package-docs contracts for the Storybook sandbox CSS ([84ba399](https://github.com/szTheory/accrue/commit/84ba399dfe5af0f9550302201dcc328737cee298))
* **254-03:** satisfy mix credo --strict for the Phase 252/253 admin tests and e2e server ([e41567c](https://github.com/szTheory/accrue/commit/e41567cc87975044b62c485e6961e6d759b1973d))
* **254-03:** settle the Storybook scan on the real color-mode join (KR-254-02, KR-254-03) ([929f4a3](https://github.com/szTheory/accrue/commit/929f4a382ade9bc37ba568dbc7f8a95bb108fb35))
* **254-03:** stop the Storybook dark shim from darkening --ax-accent-readable (KR-254-02, KR-254-03) ([68587b4](https://github.com/szTheory/accrue/commit/68587b4b9a6c7365b821382698d9b8902ef0f7e5))
* **254-12:** routed accessibility defects fixed at their lowest tier; the 30 routed register entries are deleted ([3140311](https://github.com/szTheory/accrue/commit/314031172524fc158dc909ea3c974de467f75769))
* **254-15:** contain Storybook tab overflow during keyboard focus ([745cdc2](https://github.com/szTheory/accrue/commit/745cdc2d96c3e3f8e927c0ce91a9fe5c474969d5))
* **254-15:** the deep probes settle fonts, transitions and animations before they read ([8e224cf](https://github.com/szTheory/accrue/commit/8e224cf8b72af63220646a0e2bddce9fcbae9ffa))
* **254-15:** the Phase 191 Connect fee drawer journey expects the 254-12 scroll-region tab stop ([c07dd8f](https://github.com/szTheory/accrue/commit/c07dd8fced18fdb8d92b3c1bced053d856707397))
* **254-15:** the Phase 199 overlay specs wait for a closed menu and expect focus on the owning menu button ([810365c](https://github.com/szTheory/accrue/commit/810365c1d458a6b44a29ea57f8fd5fe5ebd8a7e7))
* **256-02:** normalize navigation hrefs for root mount ([d36782f](https://github.com/szTheory/accrue/commit/d36782fd775011c6915046a79967e9b7f5216d3f))
* **256.1-03:** preserve legacy payment redirect targets ([468387b](https://github.com/szTheory/accrue/commit/468387b0f22f11c13ef60a7bb4a3304bddf77a3e))
* **256.1-09:** anchor unmarked rendered sections ([dd4a987](https://github.com/szTheory/accrue/commit/dd4a987ab268e829e6190285f28a0bcb15cb2e6a))
* **256.1-09:** reconcile rendered Area section anchors ([85a9c64](https://github.com/szTheory/accrue/commit/85a9c644ed4f70392aa7b792c94235efe82c9926))
* **256.1-09:** reconcile rendered semantic sections ([5a4eb12](https://github.com/szTheory/accrue/commit/5a4eb1239b70579a0b4c9c0e343a6ea21f994bbf))
* **256.1-10:** add Storybook portal target bootstrap ([056d5e9](https://github.com/szTheory/accrue/commit/056d5e94741567259530aed91c8c299955242570))
* **256.1-10:** keep custom Storybook bundle hook-only ([ea4d430](https://github.com/szTheory/accrue/commit/ea4d430377d86d95217139ddd4e27197e77e6bad))
* **256.1-15:** resolve sample captures from bundle root ([0754809](https://github.com/szTheory/accrue/commit/07548098cd3bc3d8fe025109ceae32a1393f6f5c))
* **256.1-18:** frame invoice and scope webhook summary ([28b33eb](https://github.com/szTheory/accrue/commit/28b33eb5edd143f2471c8947b4068562b529ec11))
* **256.1-20:** retain seeded route preflight blocker ([3fd1e64](https://github.com/szTheory/accrue/commit/3fd1e64adabaa7712e27001c5a054c1e41c636e9))
* **256.1-21:** repair billing Storybook cold-start routes ([81d6981](https://github.com/szTheory/accrue/commit/81d69811b237125d899bd873f7de4eb0ff4542b0))
* **256:** address phase review blockers ([e1d82cf](https://github.com/szTheory/accrue/commit/e1d82cf47b0dcc84b17e6b9cc37a110e4cc75923))
* **256:** close scope and mobile navigation findings ([c304eee](https://github.com/szTheory/accrue/commit/c304eeea8007d0f7e49da0c0dfdf6524d318b530))
* **257-06:** harden async evidence loading ([2ea499c](https://github.com/szTheory/accrue/commit/2ea499c6f13eea30aafb83ba188c3e1541ef20e6))
* **257-06:** keep provider subscription IDs truthful ([305ec9f](https://github.com/szTheory/accrue/commit/305ec9f21125cd64c0285c651d6917752a3d488b))
* **257-08:** apply Accrue profile consistently across themes ([85e1fcb](https://github.com/szTheory/accrue/commit/85e1fcb1cccb5ff6595eebe797956323a6cc1507))
* **257.1-02:** bind native docs captures and exact review set ([6daaaec](https://github.com/szTheory/accrue/commit/6daaaeca72fb0e08d983098f0241b48a33a84c21))
* **257.1-04:** bind exact recovery review evidence ([91feb9b](https://github.com/szTheory/accrue/commit/91feb9be9610542011aa62f97be6a017154a3795))
* **257.1-05:** capture complete audit-delivery regions ([a8eb423](https://github.com/szTheory/accrue/commit/a8eb423a5c7a4aea33261737460f6d703b8f8b05))
* **257.10-01:** clarify coupon records are local ([4a9fe54](https://github.com/szTheory/accrue/commit/4a9fe54cd6447e43cb397c1e32e73d6edd6ba492))
* **257.10-01:** scope coupon return assertion ([a6f5dbb](https://github.com/szTheory/accrue/commit/a6f5dbb81b0513eafc316719b9b01e88db70e03b))
* **257.10-03:** align unnamed coupon identity labels ([1175258](https://github.com/szTheory/accrue/commit/11752585ec8cab3ebd0bb3835433cb6ccd799cd1))
* **257.10-03:** label commercial row read failures ([a9aecab](https://github.com/szTheory/accrue/commit/a9aecab85c862bdc3c14b5abbe23c71fd46e81e8))
* **257.10:** WR-01 redirect malformed detail IDs ([0843afe](https://github.com/szTheory/accrue/commit/0843afeaf9ed256e57f0e8a2a44001ffe93726d6))
* **257.12-01:** make static coupon controls clear ([0021260](https://github.com/szTheory/accrue/commit/00212608644cad7e6b64b5a8004f85d36c14ee7f))
* **257.12-03:** show Connect account destinations at rest ([36e1e3a](https://github.com/szTheory/accrue/commit/36e1e3a13c59eab6dd81043b1dffd2b93a905cad))
* **257.13-01:** guard refund balance and isolate Braintree evidence ([08c85e5](https://github.com/szTheory/accrue/commit/08c85e56b7dbdc938ab0603537079ba6984950ad))
* **257.13-01:** keep billing catalog evidence static ([b8a673c](https://github.com/szTheory/accrue/commit/b8a673cad2cbd1ac6ffafeb3ed1349d9c4b6aa8c))
* **257.13-03:** give focused skip link a dedicated row ([7198b44](https://github.com/szTheory/accrue/commit/7198b44d9ee36096bbd67d8ad75de0697d879622))
* **257.13-03:** prioritize skip link in shell order ([de11ef9](https://github.com/szTheory/accrue/commit/de11ef9c49f36262ed1c3ccdcd59c5b15e2090e0))
* **257.1:** CR-02 guard fixture reset server address ([95ea938](https://github.com/szTheory/accrue/commit/95ea938516819c45b95bfd6dfec4b1797749ffdb))
* **257.1:** CR-03 bind resumed images to interruption receipt ([ebee520](https://github.com/szTheory/accrue/commit/ebee52072eb506b1e8cfea2f768a6614fd26df6e))
* **257.1:** WR-02 allow pre-manifest pilot capture ([c54999d](https://github.com/szTheory/accrue/commit/c54999dd495506db10db52436f64ec1c854330f2))
* **257.3-01:** preserve customer filter history and scope ([17b635b](https://github.com/szTheory/accrue/commit/17b635bc3e483527154b9f84cacbe70007ee7dcc))
* **257.3-01:** stabilize Customer reset anchors ([f5fdb1c](https://github.com/szTheory/accrue/commit/f5fdb1c783358b0467c9baf79d6eec43c9761b7d))
* **257.3:** sanitize Customer filter transport metadata ([baf1539](https://github.com/szTheory/accrue/commit/baf1539303a69043ee75bc0cbc0925f34da376f8))
* **257.4-03:** distinguish payment identities ([44efbd5](https://github.com/szTheory/accrue/commit/44efbd5d99eb456132d1990503051e41a9c332f0))
* **257.4-03:** keep Connect ID secondary ([72079eb](https://github.com/szTheory/accrue/commit/72079eb6322a1c9610d9c36d2cc071252fa59240))
* **257.4-03:** restore embedded invoice identity ([672c828](https://github.com/szTheory/accrue/commit/672c8282742fc8924f6c06fc8e3cc37a706dc7b1))
* **257.4-04:** close identity review and acceptance ([120099a](https://github.com/szTheory/accrue/commit/120099a50002393202ae1a232d09162cf75556fd))
* **257.5-01:** clarify filtered and unavailable subscription states ([4636d32](https://github.com/szTheory/accrue/commit/4636d32d2d66fc97994239c96b02e498347a1fea))
* **257.5-01:** preserve full matched collection capture ([51c8fca](https://github.com/szTheory/accrue/commit/51c8fca24046e75035bb9b1ac65d1485bd936341))
* **257.5-07:** enforce exact closeout evidence bindings ([1f22589](https://github.com/szTheory/accrue/commit/1f225894cd603bb98e007342ced57b854ae03623))
* **257.6-02:** require complete organization MRR groups ([1a03156](https://github.com/szTheory/accrue/commit/1a031565b9ae40eb99c30a1c68c58825d5a805fd))
* **257.6:** close recovery outcome verification ([792c302](https://github.com/szTheory/accrue/commit/792c3026c8de0bc03216482450e1c63691927445))
* **257.7-02:** align adjacent Audit Events copy consumers ([c0c88d2](https://github.com/szTheory/accrue/commit/c0c88d25addf22471e5b314c78248d846f923a18))
* **257.7-04:** secure activity evidence closeout ([8b542fe](https://github.com/szTheory/accrue/commit/8b542fead48e49c4ecaca336fd2df5263af64666))
* **257.7:** align activity actor and history copy ([5bd5508](https://github.com/szTheory/accrue/commit/5bd55081b72a0faa6cf7fa18ed3b76b8d0bc64bb))
* **257:** preserve direct customer tab return ([23cf33e](https://github.com/szTheory/accrue/commit/23cf33e6a1c27be5b057aa7f18be90f244cd6811))
* **262-02:** keep Audit Events story returns local ([17d1d07](https://github.com/szTheory/accrue/commit/17d1d0710e2967df3995e31a3fcc63678f8f9ac1))
* **262-02:** resolve archived catalog audit references ([bec846f](https://github.com/szTheory/accrue/commit/bec846f5953fc6201ebaf1646e864265db946b31))
* **262-03:** use exact invoice subject filter ([3b34502](https://github.com/szTheory/accrue/commit/3b345024bec4a802b19a7f2fdbd3c80807c621ac))
* **262:** account for accessible static retry note ([37770d2](https://github.com/szTheory/accrue/commit/37770d2c0ad68c1149bdc666b98a588aa49c75e4))
* **262:** address iteration 3 audit event review warnings ([a194064](https://github.com/szTheory/accrue/commit/a1940645826023fa76151cdba2b3a3f55fdbd62f))
* **262:** WR-01 route invoice events to supported local filter ([f99b9f2](https://github.com/szTheory/accrue/commit/f99b9f244b62c54e69fc14f7291bb4f0393ae319))
* **262:** WR-02 filter mounted invoice events ([ea6b8d7](https://github.com/szTheory/accrue/commit/ea6b8d700234643172fa445a867d8d7bec3ff25e))
* **262:** WR-03 keep invoice event link local in flow ([80c2a8c](https://github.com/szTheory/accrue/commit/80c2a8ca243f7417b925787b4ef5e1ce53b455cd))
* **262:** WR-04 hide missing billing subject destinations ([84d6f54](https://github.com/szTheory/accrue/commit/84d6f5415c86501e52e9caafb0d32982de2a5e27))
* **262:** WR-04 include subject ID in return test input ([8c201a1](https://github.com/szTheory/accrue/commit/8c201a12323b38d69a376f7eac8560708f8b8140))
* **263-03:** hide refund entry while dispatching ([c2daf8a](https://github.com/szTheory/accrue/commit/c2daf8aa0cf54bacb56f722d5369c29bf8ec0518))
* **265-01:** consolidate invoice detail action ([b11df74](https://github.com/szTheory/accrue/commit/b11df746a42080ddc73ca44a4e4f8b36bb5f299b))
* **265-02:** namespace composed Payment IDs ([dfe727e](https://github.com/szTheory/accrue/commit/dfe727eb60a8bb21c7d41e8f3dbef8bf9fe666ce))
* **265-03:** align selected billing UI roles ([78b6b0d](https://github.com/szTheory/accrue/commit/78b6b0d35cc2aace416df9705c9f8407c9a22a37))
* **265-03:** expose failure anchors and keep preview retry inert ([9d0c549](https://github.com/szTheory/accrue/commit/9d0c54961a252cac11dc683963094a5b3be2bfd3))
* **265-04:** refine invoice collection from owner feedback ([3902e49](https://github.com/szTheory/accrue/commit/3902e49d2a02262dd7e5bd8f21044ef1f2fcd07a))
* **265:** prepare verified owner review checkpoint ([10ade63](https://github.com/szTheory/accrue/commit/10ade63f0bb49282e138f8188121bfa88a104684))
* **admin:** clarify billing action review context ([0b3cbc2](https://github.com/szTheory/accrue/commit/0b3cbc2f64b8b129cf9873e74937838eab34ecea))
* **admin:** clarify customer investigation and patch peer tabs ([9bdbd3a](https://github.com/szTheory/accrue/commit/9bdbd3aae9a8ffb5648a4acd13bba39bbb3ea326))
* **admin:** clarify subscription cancellation outcomes ([5667684](https://github.com/szTheory/accrue/commit/56676841187acc2ee33b62f4a09bb196c4b72290))
* **admin:** clarify subscription plan evidence ([8fbdd61](https://github.com/szTheory/accrue/commit/8fbdd61b8df423ed5bc959fda2cbdfdebe253390))
* **admin:** clear dialyzer findings surfaced under OTP 28 ([36b345b](https://github.com/szTheory/accrue/commit/36b345b310981f77bf3ff2268150887fd7fc1526))
* **admin:** close Connect review findings ([79dc5a1](https://github.com/szTheory/accrue/commit/79dc5a1fbd8f575f91b649606f853cef89609ef4))
* **admin:** close invoice review findings for phase 265 ([7f595ef](https://github.com/szTheory/accrue/commit/7f595ef620e75471b7dfbe0f366a52cb9a0c7ac4))
* **admin:** close v1.71 Storybook review and verification ([2009efd](https://github.com/szTheory/accrue/commit/2009efd1c736199521d0cef574ec92458e29bf5d))
* **admin:** emit kitchen test updates and frozen-path reclassifications; regenerate curation artifacts ([2094c36](https://github.com/szTheory/accrue/commit/2094c3639d76348d22a1e018a527074cff23d706))
* **admin:** explain invoice balances and collection evidence ([ccc7684](https://github.com/szTheory/accrue/commit/ccc7684a3182aa6c90207b1bf4102afbee4dc3ed))
* **admin:** give standalone link targets the WCAG 2.5.8 24px minimum ([2546ee9](https://github.com/szTheory/accrue/commit/2546ee94b90ad8467e0872b15c205936fe137d46))
* **admin:** guard static invoice line item actions ([9e2dcc4](https://github.com/szTheory/accrue/commit/9e2dcc49f3aaee85d458dd756929092487cc67f8))
* **admin:** guard unconfirmed billing actions ([ad18992](https://github.com/szTheory/accrue/commit/ad18992b0dc1f50fe815bbce73939cda99c9ab88))
* **admin:** name only the inner Webhook payload region ([08b3668](https://github.com/szTheory/accrue/commit/08b366898eb0e1138e7926f9dd19953f27a4917a))
* **admin:** organize invoice detail around the billing decision ([672ae3f](https://github.com/szTheory/accrue/commit/672ae3f348a4803a1189cf1ff78d0f5fec785fe0))
* **admin:** preserve Storybook contrast and isolated evidence ([443eec6](https://github.com/szTheory/accrue/commit/443eec641ea25a6d43ad5860d731a1110d92cafe))
* **admin:** prioritize event and invoice context in Recent activity ([df1b33a](https://github.com/szTheory/accrue/commit/df1b33a25b2a8c719274ae00e8cf7b7e7e8f0c3c))
* **admin:** resolve 1.4.12, 2.4.11 and remaining 2.5.8 findings behind the Phase 253 lane ([f6014cc](https://github.com/szTheory/accrue/commit/f6014ccf5f68e52a310eaae7bc2770473b4c624a))
* **admin:** restore 44px coarse-pointer detail actions and Home footer reflow ([a6e2d6a](https://github.com/szTheory/accrue/commit/a6e2d6ab5d02e23da62ce4362e411cfb779bb46a))
* **admin:** restore filtered billing collection context ([5426052](https://github.com/szTheory/accrue/commit/5426052f74bf0fdc5ac3f58bc3cc3f334c19e611))
* **admin:** revalidate exact payment refund target ([6d18f9f](https://github.com/szTheory/accrue/commit/6d18f9f14727ff27520c1c916f4d21ed2f14a384))
* **admin:** scope controls to each Event and Activity story step ([b78caf6](https://github.com/szTheory/accrue/commit/b78caf64b90dd0336fbee8ad4238cc59ed2587db))
* **admin:** scope Phase 257 specs to isolated lane ([dbb8fad](https://github.com/szTheory/accrue/commit/dbb8fad9294a85613d89d3d60850bd2593851e89))
* **admin:** unify Storybook primitives and tighten sidebar preferences ([c1f26a3](https://github.com/szTheory/accrue/commit/c1f26a3eb4405c5c70a4f364b59b80384bb1e693))
* **admin:** use realistic billing scenarios and automated investigation acceptance ([9f62d4e](https://github.com/szTheory/accrue/commit/9f62d4e8338dd3ba0a0bd9b5e98d4bd3b42601da))
* align billing story checks with current previews ([2e7ebef](https://github.com/szTheory/accrue/commit/2e7ebefd53edc5730f0a505f5619aaa047006cfc))
* align docs and typography contract checks ([f4304e2](https://github.com/szTheory/accrue/commit/f4304e264354db5427b0fa92ffd41e6783e2b4bc))
* **ci:** re-pin frozen Phase 252/254 evidence to reachable commits ([67b568d](https://github.com/szTheory/accrue/commit/67b568d2156031cd9456584b498b18b8afacb42d))
* **ci:** repair exact-candidate gates found on dbb8fad9 ([8bb91e1](https://github.com/szTheory/accrue/commit/8bb91e1eb5023defb9dc7e83365cb4907c1e32a6))
* **ci:** repair phase acceptance contracts ([54d727f](https://github.com/szTheory/accrue/commit/54d727f1150db011e4bff1c441062c93dd9fc7f0))
* **ci:** source-anchor curation history updates ([9e65076](https://github.com/szTheory/accrue/commit/9e6507670b26d2143406da063d5f181f3d1d08d5))
* **phase-262:** close audit event review gaps ([5697847](https://github.com/szTheory/accrue/commit/5697847c5a3e924097618e02b98fbcface5ec937))
* repair exact-candidate release gates ([0774180](https://github.com/szTheory/accrue/commit/077418030e2ee3139dc91ce37a88b3ea9a0e9f50))
* resolve strict admin compile warnings ([4250530](https://github.com/szTheory/accrue/commit/4250530c3f0baa6a9caf3a1b033c8803577ccd78))
* **storybook:** keep inline search below the workbench header ([fe2aac5](https://github.com/szTheory/accrue/commit/fe2aac57e130ecfa8bd3c8b878be0a671bcb9a56))
* **storybook:** keep invoice walkthroughs in product language ([48e4a5f](https://github.com/szTheory/accrue/commit/48e4a5f69b3c419a89b1ca61209efeb5035e267e))
* **storybook:** make Filter Field previews responsive ([e8d3167](https://github.com/szTheory/accrue/commit/e8d3167668fe45e4096f5123f6827c523a3f195d))
* **storybook:** name the workbench Accrue Admin ([22fae5c](https://github.com/szTheory/accrue/commit/22fae5c676805c9c506314d230eb4e81e28ab976))
* **storybook:** omit coverage reference from Primitive navigation ([0a40887](https://github.com/szTheory/accrue/commit/0a40887b4bb8d2b461863b25a9673481c3a0988e))
* **storybook:** share Area indexes and Flow walkthroughs ([9c20435](https://github.com/szTheory/accrue/commit/9c2043540181005895aa0b6206f6ba1d90fe2fd3))
* **storybook:** show ID copy feedback in the preview ([403487a](https://github.com/szTheory/accrue/commit/403487ad3384043ee349be930e9f1c1b77cff920))


### Performance Improvements

* **254-09:** fan the pure-story composition cells out on three bounded Playwright workers ([bdbce60](https://github.com/szTheory/accrue/commit/bdbce602178f879341b6625a599a2ac2362da769))

## [1.7.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.6.0...accrue_admin-v1.7.0) (2026-10-26)

### Notes

* Compatibility only: the linked 1.7.0 release asks nothing further of the core `accrue` billing contracts beyond the entries in its own changelog. The core `accrue` package owns billing capability; this package owns only its existing UI surface, refined as listed below.

### Release highlights

* Journeys keep their place: customer, subscription, invoice, payment, coupon, promotion code, Connect, webhook, event and Recovery pages preserve the list, filters and owner scope you came from, and return links name and validate their destination.
* Actions recheck before they run: subscription, invoice, refund, payment-method and webhook-replay reviews revalidate eligibility and ownership after step-up. An outcome the provider has not confirmed is shown as not confirmed, and Accrue does not retry it.
* Lists and search read faster: labeled filters with removable chips, and a bounded global search whose pointer and keyboard selection always agree.
* Infinite lists keep every loaded row, report how many rows are loaded (of the total, when known) and say when the list ends. Record IDs are quieter and copy on click, and customers without a default payment method are labeled "Missing default method".
* Quieter header controls and billing activity, consistent page gutters and breadcrumbs, and clearer Home activity, event details and timelines.
* One time convention: the Local or UTC preference is shared across pages, and clicking a timestamp copies its exact UTC value with a confirmation that names what was copied. When the clipboard is unavailable, the exact value is shown for manual selection.
* Events and webhooks are easier to investigate: readable event labels, exact scoped links to event detail, clearer replay acceptance and read-recovery states, and raw payloads that wrap on narrow screens.
* Accessibility and small screens: 320px reflow fixes for the top bar at 200% text and for the webhook detail header, the shared keyboard focus ring on quiet links, and larger touch targets for table links and review controls on touch screens.
* The Admin theme can be locked from host config with the core `:admin_branding` `theme` option, and the chosen theme stays applied across LiveView navigation.

## [1.6.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.5.1...accrue_admin-v1.6.0) (2026-09-18)

### Notes

* Compatibility only: the linked 1.6.0 release accepts the core release-safe environment resolution and the live Stripe provider-contract fixes. The core `accrue` package owns those capabilities; this package owns only its existing UI surface.

### Features

* **230-05:** pin toolchain and re-resolve sibling lockfiles for Decimal 3 ([a81c8fb](https://github.com/szTheory/accrue/commit/a81c8fba6f25d9006fdc910d33bb85100e23cd43))


### Bug Fixes

* **232-08:** remove degraded phase-200 shadow directory (finding 2) ([3743f8a](https://github.com/szTheory/accrue/commit/3743f8a85c5f39b5cf5a497a785edb5837067b19))
* resolve milestone verification gaps ([87e0ebf](https://github.com/szTheory/accrue/commit/87e0ebf512bce76208140017eba20ecc83688ba0))

## [1.5.1](https://github.com/szTheory/accrue/compare/accrue_admin-v1.5.0...accrue_admin-v1.5.1) (2026-08-30)

### Notes

* Compatibility only: the linked 1.5.1 release accepts the core Decimal 3 and API-only entitlement-reader fixes. The core `accrue` package owns those capabilities; this package owns only its existing UI surface.

### Miscellaneous Chores

* **accrue_admin:** Synchronize accrue-monorepo versions

## [1.5.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.4.0...accrue_admin-v1.5.0) (2026-08-19)

### Notes

* Compatibility only: the linked 1.5.0 release resolves with the coordinated core `lattice_stripe ~> 2.0` and advisory entitlement-sync work. The core `accrue` package owns the new refresh contracts and grant-boundary documentation.


### Bug Fixes

* **ci:** satisfy strict admin Credo ([29c0986](https://github.com/szTheory/accrue/commit/29c0986b8970ebfec3b1df1481f1a288f5283fee))
* make Chimeway dunning recipient identity opaque ([f579bf2](https://github.com/szTheory/accrue/commit/f579bf27770bee142258682b23bae09122f662cf))

## [1.4.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.3.0...accrue_admin-v1.4.0) (2026-06-01)


### Bug Fixes

* **152:** CR-01 replace String.to_atom with String.to_existing_atom for currency ([2fd2683](https://github.com/szTheory/accrue/commit/2fd268362701427760107718c8e036c56e8f8901))
* **152:** CR-02 guard elem/2 call in CampaignTimeline arc_rows ([512b6db](https://github.com/szTheory/accrue/commit/512b6db642dd5df4eb5baaed1559bb7fe96e9bb1))
* **152:** WR-03 read failure info from event data not invoice_map in campaign_row ([43b2179](https://github.com/szTheory/accrue/commit/43b21791265f8a288ed348f3ce51284430c63ef7))
* **156-01:** address code review findings ([c6273bd](https://github.com/szTheory/accrue/commit/c6273bdfa6f92281b08adfa01a3c1ffb2d246828))
* **156-01:** constrain admin display copy on mobile ([05e201c](https://github.com/szTheory/accrue/commit/05e201c663808b24c310f76790887e13266beee3))
* **156-01:** keep recovery analytics currency formatting bounded ([76beb47](https://github.com/szTheory/accrue/commit/76beb4740e8604e8f26074ca308209e7c0b27733))
* **156-01:** restore dark admin contrast ([46e62b0](https://github.com/szTheory/accrue/commit/46e62b0ce2143a52e08a2169845f60850452f0db))

## [1.3.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.2.0...accrue_admin-v1.3.0) (2026-05-30)

**1.0.0 — Stable.** Released in lockstep with `accrue` 1.0.0. The supported integration surface for the admin package is `AccrueAdmin.Router` and the documented mount/scope helpers; see `accrue/CHANGELOG.md` and `accrue/guides/maturity-and-maintenance.md` for the v1.x stability commitment that governs both packages.

### Host-visible copy (accrue_admin)

- Webhook replay confirmations, bulk DLQ prompts, and related operator strings now live in `AccrueAdmin.Copy` / `AccrueAdmin.Copy.Locked` (Phase 27). Hosts that snapshot admin flash or HEEx literals should diff package tests when upgrading.

### Features

* **143-02:** create RecoveryLive component ([4e3973a](https://github.com/szTheory/accrue/commit/4e3973a5e297f287213aad04aa637be2530b0d30))
* **143-02:** register recovery route in router ([dea3420](https://github.com/szTheory/accrue/commit/dea342026eccafe0d652027de2ffdf147233d01d))
* **144-03:** add .ax-funnel-* CSS block to app.css (DAN-09) ([2ec7bc2](https://github.com/szTheory/accrue/commit/2ec7bc22f4ef4c60e7b65d628fce5a83a073f7dc))
* **144-03:** add AccrueAdmin.Components.FunnelChart (DAN-09) ([7e50ed4](https://github.com/szTheory/accrue/commit/7e50ed412585651755f06dea6f99edc2883b94df))
* **144-04:** wire funnel + MoneyFormatter + Exhausted-MRR rename in RecoveryLive (DAN-09, DAN-13) ([410caeb](https://github.com/szTheory/accrue/commit/410caebcf7f38b032f62646e968990b0b57810ee))
* **145-01:** create AccrueAdmin.Components.WindowSelector ([a4e0e47](https://github.com/szTheory/accrue/commit/a4e0e47eda59dfada5d097d268607faccb97853a))
* **145-01:** refactor RecoveryLive — data loading to handle_params ([f8c1ece](https://github.com/szTheory/accrue/commit/f8c1eceacb2863e35828a3be6e10409ed320e584))
* **146-03:** AtRiskTable component + ax-at-risk-* CSS classes ([e199cd4](https://github.com/szTheory/accrue/commit/e199cd4aec5d9e1146b0952bec9482e8c2b89326))
* **146-03:** wire RecoveryLive to render AtRiskTable (DAN-11 GREEN) ([f097ab6](https://github.com/szTheory/accrue/commit/f097ab62a5a645db8cca9636377d64b1a0ed783a))
* **147-02:** implement CampaignLive and drill-down routing ([060c704](https://github.com/szTheory/accrue/commit/060c704e06d1aa849a97e440f432b4e3a6671856))
* **149-02:** add DunningBanner headless component ([0ea7b08](https://github.com/szTheory/accrue/commit/0ea7b08fd70f5b99da62ab60b17b1b228743d07e))
* **v1.42:** complete Ad-hoc Invoices & Adopter Confidence milestone ([452995e](https://github.com/szTheory/accrue/commit/452995e3327220ff3b50023f82871354ec3d0f2c))


### Bug Fixes

* **145:** CR-01 remove stale active_organization_name assign from assign_shell/2 ([3698f84](https://github.com/szTheory/accrue/commit/3698f84a43d807ede37bf76ecc032dfd3ef26533))
* **145:** CR-02 capture DateTime.utc_now/0 once in window_bounds/1 clauses ([29ae506](https://github.com/szTheory/accrue/commit/29ae506717f40fa65a303480962617a2b1bd3b1d))
* **145:** WR-01 use URI to build window patch URLs safely in window_selector ([6ca402f](https://github.com/szTheory/accrue/commit/6ca402fbc32de53e79872c97547eb22c2e13265e))
* **145:** WR-02 assert correct button carries aria-current in window parameter tests ([e4fd410](https://github.com/szTheory/accrue/commit/e4fd4101b263ee44f9d2096f53f615d218964053))
* **145:** WR-03 pattern-match Events.record/1 return values in test setup blocks ([b430647](https://github.com/szTheory/accrue/commit/b4306477253547d6ca6443de73977787d3ef647a))
* **146:** resolve CR-01 GROUP BY bug, CR-02 failure reason display, WR-01/02/03 ([142f21b](https://github.com/szTheory/accrue/commit/142f21baa8b45a92f81f5c0b6c99c41ffe973e3a))
* **151-03:** resolve test coverage blockers ([21f5d6e](https://github.com/szTheory/accrue/commit/21f5d6e205eef2ad523f5d621338c5f1e6118838))
* **152-01:** correct [@since](https://github.com/since) annotation in funnel_chart.ex to canonical [@doc](https://github.com/doc) since: "1.3.0" ([5af7b87](https://github.com/szTheory/accrue/commit/5af7b87e833f4599d6ae9e6952a50b832d596762))
* **152-02:** resolve pre-existing credo issues blocking Three Zeros gate ([bd72ec1](https://github.com/szTheory/accrue/commit/bd72ec15058507eab6657db412612caf80ac9698))
* **152-03:** close accrue_admin --warnings-as-errors gaps ([01c8e32](https://github.com/szTheory/accrue/commit/01c8e32a7298fc297202204b6a983f3fdaf3ff66))
* **152-03:** give command-palette dialog an accessible name (a11y) ([de7a3fe](https://github.com/szTheory/accrue/commit/de7a3fef53247619d96a26eea60197d74fd14634))

## [1.2.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.1.2...accrue_admin-v1.2.0) (2026-05-26)


### Features

* **126-02:** add Copy.Entitlements submodule, defdelegates, export allowlist ([4fa9094](https://github.com/szTheory/accrue/commit/4fa90942351c810bf62c1103b2823e2c8847e5a5))
* **126-02:** add read-only entitlements tab to CustomerLive ([474505d](https://github.com/szTheory/accrue/commit/474505d1656a123904a3d42ffb1fcd65f171c17e))
* **129-04:** add dunning panel Copy strings (defs + delegates) ([d49fe88](https://github.com/szTheory/accrue/commit/d49fe88f9ddbb70ab4f04d09e05db61a821756f1))
* **129-04:** render read-only dunning-state ax-card + next-action/badge helpers ([b47ed88](https://github.com/szTheory/accrue/commit/b47ed88da333876c0fec3d638e5db18ac366f6e0))


### Bug Fixes

* **126:** CR-01 guard entitlements resolution against render-time crash (IN-01) ([0544d73](https://github.com/szTheory/accrue/commit/0544d73347e2910d0ed4fd2bed5e330f195d5fdc))
* **126:** WR-02 clean empty-state for drift-only customers ([8f9ff9b](https://github.com/szTheory/accrue/commit/8f9ff9bba1993c907951a4f329de5303e09c71ec))
* **126:** WR-04 compute entitlements result into socket assign for render purity ([63b9596](https://github.com/szTheory/accrue/commit/63b959612e74365b3e4e5ea47aa96a9c24a6c7fc))

## [1.1.2](https://github.com/szTheory/accrue/compare/accrue_admin-v1.1.1...accrue_admin-v1.1.2) (2026-05-08)


### Bug Fixes

* trigger 1.1.2 patch release for docs contract alignment ([1e4d970](https://github.com/szTheory/accrue/commit/1e4d9709c03bb6a98f2f24d88be6e1d601994552))

## [1.1.1](https://github.com/szTheory/accrue/compare/accrue_admin-v1.1.0...accrue_admin-v1.1.1) (2026-05-08)


### Miscellaneous Chores

* **accrue_admin:** Synchronize accrue-monorepo versions

## [1.1.0](https://github.com/szTheory/accrue/compare/accrue_admin-v1.0.0...accrue_admin-v1.1.0) (2026-05-08)


### Features

* **098-02:** add admin payment method operator controls ([03b4bd0](https://github.com/szTheory/accrue/commit/03b4bd0659d6f070d4f4d31aa895559b73007eb9))
* **099-03:** implement LiveView charge detail refund capabilities ([cb1d44f](https://github.com/szTheory/accrue/commit/cb1d44fd2bd7e75ba0d9df0abf5512d0d2adf617))
* **118-02:** add admin subscription change actions ([9430313](https://github.com/szTheory/accrue/commit/94303131d5a2b78fa923bb9ac367dc4dde8e1fac))
* **119:** close subscription change support contract ([03e6c9b](https://github.com/szTheory/accrue/commit/03e6c9b9ae2520f9566fba43e3adb3b9513bdf8a))


### Bug Fixes

* **092-01:** keep package changelogs at package root ([ee8792f](https://github.com/szTheory/accrue/commit/ee8792ff7632252958ae2fee82aa8ba2faeff38c))
* **098:** close review findings and normalize locks ([e277987](https://github.com/szTheory/accrue/commit/e2779872e11443bf1036c92904159cd66c18dc3a))
* **113-02:** gate portal cancellation flows by provider ([d20fdc1](https://github.com/szTheory/accrue/commit/d20fdc1758709ecd7aa0c2b083709f16322868bd))
* **113:** tighten braintree destructive action gating ([3340b33](https://github.com/szTheory/accrue/commit/3340b3345ae52beb8263e56050e69e9ec6629263))

## [0.3.1](https://github.com/szTheory/accrue/compare/accrue_admin-v0.3.0...accrue_admin-v0.3.1) (2026-04-22)

### Bug Fixes

* **ci:** keep package `mix.exs` `@version` aligned with published Hex ([13bfece](https://github.com/szTheory/accrue/commit/13bfece3a7325ace974bc119b3699321781e9d51))
* **ci:** restore accrue and accrue_admin `mix.exs` `@version` to 0.2.0 ([2d15aa8](https://github.com/szTheory/accrue/commit/2d15aa84641da2bdd947b8ba1b1b59ef32c3c792))
* **monorepo:** align accrue 0.3.0 with accrue_admin for CI lockstep ([017b38b](https://github.com/szTheory/accrue/commit/017b38bf73b7725b5da6fb6b26cebc8c2a3a7d6a))

## [0.3.0](https://github.com/szTheory/accrue/compare/accrue_admin-v0.2.0...accrue_admin-v0.3.0) (2026-04-20)

### Features

* **07-admin-ui-accrue-admin-08:** add admin asset build workflow and docs ([4894633](https://github.com/szTheory/accrue/commit/48946339552fa6558a844dee5c98708556a4c995))
* **07-admin-ui-accrue-admin-08:** add compile-gated dev admin surfaces ([ecc631f](https://github.com/szTheory/accrue/commit/ecc631fefbbb139849592dea9249d37c93ac2157))
* **09-05:** finish accrue_admin release docs surface ([7d60398](https://github.com/szTheory/accrue/commit/7d60398b79fa486ca9aecae84d9b63a76e6d2a25))
* **15-02:** harden responsive browser trust coverage ([60e4984](https://github.com/szTheory/accrue/commit/60e498483a6e84bf5950c778fa06d7eeed741fc8))
* **19-04:** surface admin tax risk state ([f41d539](https://github.com/szTheory/accrue/commit/f41d53996223cd62ef1b3623985f05a690aed778))
* **20-03:** thread admin owner scope through mount session ([349c6ab](https://github.com/szTheory/accrue/commit/349c6ab86abbb1e0c43e3df52041ba45fd30609c))
* **20-04:** enforce owner-aware admin loaders ([2568995](https://github.com/szTheory/accrue/commit/25689955e56099d916be8853ee86e8a5e0522cf6))
* **20-05:** deny scoped customer and subscription detail routes ([fa13ca1](https://github.com/szTheory/accrue/commit/fa13ca1388794917bcebea567a287b713d600c1b))
* **20-05:** scope admin event feeds to the active organization ([0084d8e](https://github.com/szTheory/accrue/commit/0084d8eee742ca0b696ca46b525688f9c6eb5f5c))
* **20-06:** gate webhook replay on owner proof ([b909dff](https://github.com/szTheory/accrue/commit/b909dff9a8768e97fff5311fab60766bb0e79069))
* v1.4 ecosystem stability, demo visuals, and admin browser bundle ([647e683](https://github.com/szTheory/accrue/commit/647e68308857d6e1e82422afd783b177e55be7d8))

### Bug Fixes

* **09-06:** clear release readiness blockers ([ffe3507](https://github.com/szTheory/accrue/commit/ffe350739b707960d701d326cf42a099bef20934))
* **12-07:** activate strict package docs verifier ([68e300a](https://github.com/szTheory/accrue/commit/68e300acae1187b44ff1d41880c63da954a25d8d))
* **19:** resolve tax rollout review findings ([a36d0ea](https://github.com/szTheory/accrue/commit/a36d0ea3b2177fcbc5c5b42ecc0699630868859c))
* **20:** close admin organization scope gaps ([fabea14](https://github.com/szTheory/accrue/commit/fabea1448e2cf0a33dfab0405c4527c241046b1a))
* **20:** resolve org billing review findings ([061b818](https://github.com/szTheory/accrue/commit/061b8186d106e5bb364193a0179ecf7c92956ec1))
* **ci:** keep package `mix.exs` `@version` aligned with published Hex ([13bfece](https://github.com/szTheory/accrue/commit/13bfece3a7325ace974bc119b3699321781e9d51))
* **ci:** restore accrue and accrue_admin `mix.exs` `@version` to 0.2.0 ([2d15aa8](https://github.com/szTheory/accrue/commit/2d15aa84641da2bdd947b8ba1b1b59ef32c3c792))
* clear ci release blockers ([4dd3382](https://github.com/szTheory/accrue/commit/4dd33823c926831ef4650a7106d72c5072cac278))
* correct hexdocs package readmes ([066483d](https://github.com/szTheory/accrue/commit/066483d236b415579a178827a4cdd45bfb5911f9))
* migrate e2e database from correct path ([c12a3f4](https://github.com/szTheory/accrue/commit/c12a3f4bb96e82771daa58fba89a84449f68bdcf))
* **monorepo:** align accrue 0.3.0 with accrue_admin for CI lockstep ([017b38b](https://github.com/szTheory/accrue/commit/017b38bf73b7725b5da6fb6b26cebc8c2a3a7d6a))
* stabilize ci release gate ([edc639d](https://github.com/szTheory/accrue/commit/edc639d7027b58658991d705f4f6764beeac8ce8))

## [0.2.0](https://github.com/szTheory/accrue/compare/accrue_admin-v0.1.2...accrue_admin-v0.2.0) (2026-04-19)


### Features

* **15-02:** harden responsive browser trust coverage ([60e4984](https://github.com/szTheory/accrue/commit/60e498483a6e84bf5950c778fa06d7eeed741fc8))
* **19-04:** surface admin tax risk state ([f41d539](https://github.com/szTheory/accrue/commit/f41d53996223cd62ef1b3623985f05a690aed778))
* **20-03:** thread admin owner scope through mount session ([349c6ab](https://github.com/szTheory/accrue/commit/349c6ab86abbb1e0c43e3df52041ba45fd30609c))
* **20-04:** enforce owner-aware admin loaders ([2568995](https://github.com/szTheory/accrue/commit/25689955e56099d916be8853ee86e8a5e0522cf6))
* **20-05:** deny scoped customer and subscription detail routes ([fa13ca1](https://github.com/szTheory/accrue/commit/fa13ca1388794917bcebea567a287b713d600c1b))
* **20-05:** scope admin event feeds to the active organization ([0084d8e](https://github.com/szTheory/accrue/commit/0084d8eee742ca0b696ca46b525688f9c6eb5f5c))
* **20-06:** gate webhook replay on owner proof ([b909dff](https://github.com/szTheory/accrue/commit/b909dff9a8768e97fff5311fab60766bb0e79069))
* v1.4 ecosystem stability, demo visuals, and admin browser bundle ([647e683](https://github.com/szTheory/accrue/commit/647e68308857d6e1e82422afd783b177e55be7d8))


### Bug Fixes

* **12-07:** activate strict package docs verifier ([68e300a](https://github.com/szTheory/accrue/commit/68e300acae1187b44ff1d41880c63da954a25d8d))
* **19:** resolve tax rollout review findings ([a36d0ea](https://github.com/szTheory/accrue/commit/a36d0ea3b2177fcbc5c5b42ecc0699630868859c))
* **20:** close admin organization scope gaps ([fabea14](https://github.com/szTheory/accrue/commit/fabea1448e2cf0a33dfab0405c4527c241046b1a))
* **20:** resolve org billing review findings ([061b818](https://github.com/szTheory/accrue/commit/061b8186d106e5bb364193a0179ecf7c92956ec1))

## [0.1.2](https://github.com/szTheory/accrue/compare/accrue_admin-v0.1.1...accrue_admin-v0.1.2) (2026-04-16)


### Bug Fixes

* correct hexdocs package readmes ([066483d](https://github.com/szTheory/accrue/commit/066483d236b415579a178827a4cdd45bfb5911f9))

## [0.1.1](https://github.com/szTheory/accrue/compare/accrue_admin-v0.1.0...accrue_admin-v0.1.1) (2026-04-16)


### Bug Fixes

* clear ci release blockers ([4dd3382](https://github.com/szTheory/accrue/commit/4dd33823c926831ef4650a7106d72c5072cac278))
* migrate e2e database from correct path ([c12a3f4](https://github.com/szTheory/accrue/commit/c12a3f4bb96e82771daa58fba89a84449f68bdcf))
* stabilize ci release gate ([edc639d](https://github.com/szTheory/accrue/commit/edc639d7027b58658991d705f4f6764beeac8ce8))
