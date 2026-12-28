
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |Browser-example) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/DispatchOp
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        '*root-states-seed $ %{} 'CodeEntry
          :doc "|Cached root States carrier bound once via respo.hooks/bind-states-op so memoized subtrees keep a stable scoped op token across renders."
          :code $ quote $ defref *root-states-seed
            assert-type None $ Option respo.schema/States
          :schema $ quote $ Ref (Option respo.schema/States)
        'LogPlugin $ %{} 'CodeEntry
          :doc "|Nominal stateful log plugin returned by use-log, implementing RespoPlugin (.ui) and LogPluginOps (.logs, .append-log!, .clear-logs!)."
          :code $ quote $ defstruct LogPlugin (:impls RespoPlugin LogPluginOps)
            :slot $ StateSlot app.schema/LogState
            :mark String
          :schema $ quote StructDef
        'LogPlugin-LogPluginOps $ %{} 'CodeEntry
          :code $ quote $ defimpl LogPlugin LogPluginOps
            .logs $ fn (self)
              :entries $ .get $ :slot self
            .append-log! $ fn (self entry d!)
              append-slot-log! (:slot self) entry d!
            .clear-logs! $ fn (self d!)
              clear-slot-logs! (:slot self) d!
          :schema $ quote Impl
        'LogPlugin-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl LogPlugin RespoPlugin
            .ui $ fn (self)
              comp-log-panel (:slot self) (:mark self)
          :schema $ quote Impl
        'LogPluginOps $ %{} 'CodeEntry
          :doc "|Domain operations exposed by LogPlugin alongside RespoPlugin (.ui)."
          :code $ quote $ deftrait LogPluginOps
            .logs $ Fn Self $ -> (List String)
            .append-log! $ Fn Self String
              Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .clear-logs! $ Fn Self
              Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
          :schema $ quote Trait
        'append-slot-log! $ %{} 'CodeEntry
          :doc "|Append a trimmed non-blank log entry into a StateSlot<LogState> and clear its draft."
          :code $ quote $ defn append-slot-log! (slot entry d!)
            let
                cleaned $ trim entry
              if (.blank? cleaned) &unit $ .update! slot
                fn (s)
                  fn-type $ Fn LogState $ -> LogState
                  LogState :draft | :entries $ append (:entries s) cleaned
                , d!
          :schema $ quote $ Fn (StateSlot LogState) String
            Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
            -> Unit
            :features :io :state
        'bind-root-states $ %{} 'CodeEntry
          :doc "|Bind the application's DispatchOp :states constructor at the root States tree using respo.hooks/bind-states-op."
          :code $ quote $ defn bind-root-states (raw-states)
            let
                seed $ match @*root-states-seed
                  (:some s) s
                  (:none)
                    let
                        bound $ bind-states-op
                          assert-type ({}) respo.schema/States
                          fn (cursor s)
                            fn-type $ Fn (List respo.schema/CoordKey) app.schema/StateValue (-> app.schema/DispatchOp) (:features :state)
                            app.schema/DispatchOp :states cursor s
                      reset! *root-states-seed $ Some bound
                      , bound
              .merge seed $ coerce-states-input raw-states
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue) (-> respo.schema/States) (:features :erased-cache :js-ffi :state)
          :tests $ [] $ %{} 'TestEntry (:name |binds-app-dispatch-op-across-nested-branches)
            :code $ quote $ let
                b1 $ bind-root-states $ :states app.schema/store
                b2 $ bind-root-states $ :states app.schema/store
                nested $ >> (>> b1 :a) :details
                op $ respo.hooks/build-states-op nested ([] :a :details) true
                next-store $ app.updater/updater app.schema/store op
                toggled $ use-toggle
                  >>
                    >>
                      bind-root-states $ :states next-store
                      , :a
                    , :details
                  , false
              assert= b1 b2
              assert= true $ .on? toggled
            :tags $ #{} :unit
        'clear-slot-logs! $ %{} 'CodeEntry
          :doc "|Clear recorded log entries on a StateSlot<LogState> while preserving any in-progress draft."
          :code $ quote $ defn clear-slot-logs! (slot d!)
            .update! slot
              fn (s)
                fn-type $ Fn LogState $ -> LogState
                .assoc s :entries $ []
              , d!
          :schema $ quote $ Fn (StateSlot LogState)
            Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
            -> Unit
            :features :io :state
        'comp-container $ %{} 'CodeEntry
          :doc "|Root showcase component demonstrating bind-states-op, use-state, use-toggle, use-scroll, comp-sticky-bar, comp-back-top, and polymorphic use-log."
          :code $ quote $ defcomp comp-container (store)
            let
                states $ bind-root-states $ :states store
                content-slot $ use-state states (Map Tag String)
                  {} $ :content |
                content $ .unwrap-or
                  get (.get content-slot) :content
                  , |
                compact-toggle $ use-toggle (>> states :compact) false
                feed-scroll $ use-scroll (>> states :feed-scroll)
                  -> (scroll-options) (.with-sticky-threshold 12) (.with-bottom-offset 24)
                log-plugin $ use-log (>> states :cont)
                  if (.blank? content) |CONTAINER $ str |CONTAINER: content
              div
                {} $ :style $ .merge ui/global ui/column
                  {} $ :padding |12px
                div
                  {} $ :style ui/row-middle
                  input $ {} (:value content) (:placeholder "|Log message / mark")
                    :style $ .merge ui/expand ui/input
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :js-ffi :state
                      let
                          next-text $ read-event-text e
                        .update! content-slot
                          fn (s)
                            fn-type $ Fn (Map Tag String)
                              -> $ Map Tag String
                            assoc s :content next-text
                          , d!
                  space-x 8
                  button $ {} (:style ui/button) (:inner-text |Run)
                    :on-click $ fn (_e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      .append-log! log-plugin
                        if (.blank? content) "|ran action" content
                        , d!
                  space-x 8
                  button $ {} (:style ui/button)
                    :inner-text $ if (.on? compact-toggle) "|Compact: ON" "|Compact: OFF"
                    :on-click $ fn (_e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      .toggle! compact-toggle d!
                  space-x 16
                  <> $ str "|Counter: " $ :counter store
                  space-x 8
                  button $ {} (:style ui/button) (:inner-text "|Inc counter")
                    :on-click $ fn (_e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ app.schema/DispatchOp :inc
                space-y 12
                div
                  ->
                    DomProps :class-name (Some style-scroll-feed) :data-name $ Some |scroll-feed
                    .attach-behavior feed-scroll
                  comp-sticky-bar
                    span ({})
                      <> $ str "|Polymorphic Hooks · scrolled=" (.scrolled? feed-scroll) "| · near-bottom=" (.near-bottom? feed-scroll) "| · logs=" $ count (.logs log-plugin)
                    , feed-scroll None
                  memo-comp-by :a comp-demo (>> states :a) |A 10
                  memo-comp-by :a2 comp-demo (>> states :a2) |A2 10
                  memo-comp-by :a3 comp-demo (>> states :a3) |A3 10
                  memo-comp-by :a4 comp-demo (>> states :a4) |A4 10
                  memo-comp-by :a5 comp-demo (>> states :a5) |A5 10
                  if (.on? compact-toggle)
                    respo.schema/RenderNode :element $ div
                      {} $ :style $ {} (:padding |8px)
                        :color $ hsl 0 0 45
                      <> $ str "|Compact mode active · root logs: " $ count (.logs log-plugin)
                    respo.schema/RenderNode :component $ .ui log-plugin
                  comp-back-top feed-scroll None
          :schema $ quote $ Fn app.schema/Store (-> respo.schema/Component) (:features :erased-cache :io :js-ffi :state)
          :tests $ [] $ %{} 'TestEntry (:name |renders-sticky-bar-toggle-scroll-and-back-top)
            :code $ quote $ do (respo.hooks/clear-all-ephemeral-refs!) (respo.core/clear-cache!)
              let
                  *current $ ref app.schema/store
                  d! $ fn (op)
                    fn-type $ Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                    reset! *current $ app.updater/updater @*current op
                    , &unit
                  render-html $ fn (st)
                    fn-type $ Fn app.schema/Store (-> String) (:features :erased-cache :io :js-ffi :state)
                    respo.memo/begin-memo-frame!
                    let
                        tree $ comp-container st
                      respo.memo/finish-memo-frame!
                      respo.render.html/make-string tree
                  html0 $ render-html @*current
                assert= true $ .includes? html0 "|data-scrolled=\"false\""
                assert= true $ .includes? html0 "|data-name=\"back-top-hidden\""
                assert= true $ .includes? html0 "|Compact: OFF"
                let
                    states0 $ bind-root-states $ :states @*current
                    toggle0 $ use-toggle (>> states0 :compact) false
                    scroll0 $ use-scroll (>> states0 :feed-scroll)
                      -> (scroll-options) (.with-sticky-threshold 12) (.with-bottom-offset 24)
                  .toggle! toggle0 d!
                  respo.hooks/sync-scroll-metrics! scroll0 48 900 300 d!
                let
                    html1 $ render-html @*current
                  assert= true $ .includes? html1 "|Compact: ON"
                  assert= true $ .includes? html1 "|data-scrolled=\"true\""
                  assert= true $ .includes? html1 "|data-name=\"back-top\""
              respo.core/clear-cache!
              respo.hooks/clear-all-ephemeral-refs!
            :tags $ #{} :unit
        'comp-demo $ %{} 'CodeEntry
          :doc "|Memoized demo card combining typed use-state, use-toggle disclosure, and nested use-log plugin."
          :code $ quote $ defcomp comp-demo (states mark _level)
            let
                draft-slot $ use-state states (Map Tag String)
                  {} $ :draft |
                state $ .get draft-slot
                draft $ .unwrap-or (get state :draft) |
                details-toggle $ use-toggle (>> states :details) true
                log-plugin $ use-log (>> states :demo) (str |DEMO- mark)
              println |Called: mark
              div
                {} $ :style $ {}
                  :border $ str "|1px solid " $ hsl 0 0 90
                  :border-radius |6px
                  :padding |8px
                div
                  {} $ :style ui/row-middle
                  input $ {} (:value draft) (:placeholder "|Demo draft") (:style ui/input)
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :js-ffi :state
                      let
                          next-draft $ read-event-text e
                        .update! draft-slot
                          fn (s)
                            fn-type $ Fn (Map Tag String)
                              -> $ Map Tag String
                            assoc s :draft next-draft
                          , d!
                  space-x 8
                  <> $ str "|This is a demo: " mark
                  space-x 8
                  button $ {} (:style ui/button)
                    :inner-text $ if (.on? details-toggle) "|Hide details" "|Show details"
                    :on-click $ fn (_e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      .toggle! details-toggle d!
                if (.on? details-toggle)
                  div ({})
                    pre $ {}
                      :style $ {}
                        :background $ hsl 0 0 95
                        :padding "|4px 8px"
                      :inner-text $ trim $ format-cirru-edn state
                    .ui log-plugin
                  span $ {}
          :schema $ quote $ Fn respo.schema/States String Number (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-log-panel $ %{} 'CodeEntry
          :doc "|View component rendered by LogPlugin's RespoPlugin (.ui) implementation."
          :code $ quote $ defcomp comp-log-panel (slot mark)
            let
                state $ .get slot
                draft $ :draft state
                entries $ :entries state
              [] (effect-log mark)
                div
                  {} $ :style $ {}
                    :border $ str "|1px solid " $ hsl 0 0 88
                    :border-radius |6px
                    :padding |8px
                  div
                    {} $ :style ui/row-middle
                    <> $ str "|LOG ::: " mark "| (" (count entries) "|)"
                    space-x 8
                    input $ {} (:value draft) (:placeholder "|Append log entry") (:style ui/input)
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :js-ffi :state
                        let
                            next-draft $ read-event-text e
                          .update! slot
                            fn (s)
                              fn-type $ Fn LogState $ -> LogState
                              .assoc s :draft next-draft
                            , d!
                    space-x 8
                    button $ {} (:style ui/button) (:inner-text |Append)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        append-slot-log! slot draft d!
                    space-x 8
                    button $ {} (:style ui/button) (:inner-text |Clear)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/DispatchOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        clear-slot-logs! slot d!
                  if (empty? entries)
                    div
                      {} $ :style $ {} (:padding "|4px 0")
                        :color $ hsl 0 0 55
                      <> "|No logs recorded yet."
                    create-element-list :div
                      {} $ :style $ {} (:padding-top |6px)
                      map-indexed entries $ fn (idx item)
                        fn-type $ Fn Number String $ -> respo.schema/Element
                        div
                          {} $ :style $ {} (:font-family ui/font-code) (:font-size |12px) (:padding "|2px 0")
                          <> $ str |# (inc idx) "| " item
          :schema $ quote $ Fn (StateSlot LogState) String (-> respo.schema/Component) (:features :io :js-ffi :state)
        'effect-log $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-log (mark) (action _el _at?)
            js-ffi.browser/console-log! $ str-spaced "|Effect happen:" mark action
          :schema $ quote $ Fn String (-> respo.schema/Effect) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |constructs-typed-effect)
            :code $ quote $ assert= :effect-log
              :name $ effect-log |demo
            :tags $ #{} :unit
        'read-event-text $ %{} 'CodeEntry
          :doc "|Extract string text from a typed RespoEvent :value payload."
          :code $ quote $ defn read-event-text (e)
            match
              js-nullish->option $ :value e
              (:some val)
                match val
                  (String s) s
                  (Number n) (to-string n)
                  (Bool b) (to-string b)
                  (Tag t) (to-string t)
                  _ |
              (:none) |
          :schema $ quote $ Fn respo.schema/RespoEvent (-> String) (:features :js-ffi)
        'style-scroll-feed $ %{} 'CodeEntry
          :doc "|Bounded scrollable container style for demonstrating use-scroll, comp-sticky-bar, and comp-back-top."
          :code $ quote $ defstyle style-scroll-feed
            {} $ |& $ {} (:max-height |540px) (:overflow-y :auto) (:display :flex) (:flex-direction :column) (:gap |12px) (:padding |8px)
              :border $ str "|1px solid " $ hsl 0 0 88
              :border-radius |8px
          :schema $ quote String
        'use-log $ %{} 'CodeEntry
          :doc "|Polymorphic stateful logging hook built on respo.hooks/use-state, returning a nominal LogPlugin implementing RespoPlugin and LogPluginOps."
          :code $ quote $ defn use-log (states mark)
            LogPlugin :slot (use-state states app.schema/LogState default-log-state) :mark mark
          :schema $ quote $ Fn respo.schema/States String (-> LogPlugin)
          :tests $ [] $ %{} 'TestEntry (:name |polymorphic-log-plugin-lifecycle)
            :code $ quote $ let
                sandbox $ respo.hooks/make-hook-sandbox
                d! $ .dispatcher sandbox
                p0 $ use-log
                  >> (.states sandbox) :audit
                  , |AUDIT
                html0 $ respo.render.html/make-string $ .ui p0
              assert= ([]) (.logs p0)
              assert= true $ .includes? html0 "|LOG ::: AUDIT (0)"
              .append-log! p0 "|  first event  " d!
              let
                  p1 $ use-log
                    >> (.states sandbox) :audit
                    , |AUDIT
                assert= ([] "|first event") (.logs p1)
                .append-log! p1 "|second event" d!
              let
                  p2 $ use-log
                    >> (.states sandbox) :audit
                    , |AUDIT
                  html2 $ respo.render.html/make-string $ .ui p2
                assert= ([] "|first event" "|second event") (.logs p2)
                assert= true $ .includes? html2 "|LOG ::: AUDIT (2)"
                assert= true $ .includes? html2 "|first event"
                assert= true $ .includes? html2 "|second event"
                .append-log! p2 "|   " d!
                assert= 2 $ .dispatch-count sandbox
                .clear-logs! p2 d!
              let
                  p3 $ use-log
                    >> (.states sandbox) :audit
                    , |AUDIT
                assert= ([]) (.logs p3)
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.core :as ui)
          respo-ui.comp :refer $ comp-sticky-bar comp-back-top
          respo.core :refer $ defcomp defeffect <> >> div button span input pre create-element-list memo-comp-by
          respo.css :refer $ defstyle
          respo.comp.space :refer $ space-x space-y
          respo.schema :refer $ DomProps
          respo.hooks :refer $ StateSlot RespoPlugin bind-states-op coerce-states-input use-state use-toggle use-scroll scroll-options
          respo.util.format :refer $ hsl
          app.schema :refer $ LogState default-log-state
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev? true
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} $ :storage-key |workflow
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store schema/store
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *store $ updater @*store op
            render-app!
            , &unit
          :schema $ quote $ Fn schema/DispatchOp (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! () (calcit.js/load-console-formatter!)
            println "|Running mode:" $ if config/dev? |dev |release
            render-app!
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            match (js-ffi.browser/query-selector |.app)
              (:none) (raise "|Missing .app mount target")
              (:some host) (respo.ffi.browser/narrow-element host)
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (clear-cache!) (render-app!)
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*store
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          app.config :as config
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'DispatchOp $ %{} 'CodeEntry
          :doc "|Application dispatch operations bound to the :dispatch-op type slot."
          :code $ quote $ defenum DispatchOp
            :states (List respo.schema/CoordKey) app.schema/StateValue
            :inc
          :schema $ quote EnumDef
        'LogState $ %{} 'CodeEntry
          :doc "|Typed local state managed by the polymorphic use-log hook."
          :code $ quote $ defstruct LogState (:draft String)
            :entries $ List String
          :schema $ quote StructDef
        'StateValue $ %{} 'CodeEntry
          :doc "|Typed hook payloads, cursor paths, and nested branches in the example state tree."
          :code $ quote $ defunion StateValue String Bool respo.hooks/ScrollFlags app.schema/LogState (List respo.schema/CoordKey) (Map respo.schema/CoordKey app.schema/StateValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :doc "|Root application store with cursor-addressed hook states and counter."
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
            :counter Number
          :schema $ quote StructDef
        'default-log-state $ %{} 'CodeEntry
          :doc "|Empty initial LogState with blank draft and no entries."
          :code $ quote $ def default-log-state
            LogState :draft | :entries $ []
          :schema $ quote LogState
        'store $ %{} 'CodeEntry (:doc "|Initial application store value.")
          :code $ quote $ def store
            Store :states
              {} $ :cursor $ []
              , :counter 0
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema $ :require
          respo.hooks :refer $ ScrollFlags
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :doc "|Pure reducer handling :inc and polymorphic :states updates."
          :code $ quote $ defn updater (store op)
            match op
              (:states cursor data)
                .assoc store :states $ decode-map-as
                  update-state-tree (:states store) cursor data
                  Map respo.schema/CoordKey app.schema/StateValue
              (:inc)
                .assoc store :counter $ inc $ :counter store
          :schema $ quote $ Fn app.schema/Store app.schema/DispatchOp (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |updates-counter-and-typed-hook-states)
            :code $ quote $ let
                s1 $ updater app.schema/store $ app.schema/DispatchOp :inc
                s2 $ updater s1 $ app.schema/DispatchOp :states ([] :compact) true
                s3 $ updater s2 $ app.schema/DispatchOp :states ([] :logs)
                  app.schema/LogState :draft | :entries $ [] |booted
              assert= 1 $ :counter s1
              assert= 0 $ :counter app.schema/store
              assert= 1 $ :counter s3
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require
          respo.cursor :refer $ update-state-tree
