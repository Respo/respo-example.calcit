
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |Browser-example) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/DispatchOp
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                states $ :states store
                cursor $ decode-map-as
                  .unwrap-or (get states :cursor) ([])
                  List respo.schema/CoordKey
                state $ decode-map-as
                  .unwrap-or (get states :data)
                    {} $ :content |
                  Map Tag String
                log-plugin $ use-log
                  decode-map-as (>> states :cont) (Map respo.schema/CoordKey app.schema/StateValue)
                  .unwrap $ get state :content
              [] (:effect log-plugin)
                div
                  {} $ :style $ .merge ui/global ui/column
                    {} $ :padding |8px
                  div ({})
                    input $ {}
                      :value $ .unwrap $ get state :content
                      :placeholder |Content
                      :style $ .merge ui/expand ui/input
                      :on-input $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/DispatchOp $ -> Unit
                          -> Unit
                        match
                          try-decode-map-as (:value e) (quote String)
                          (:ok value)
                            d! $ app.schema/DispatchOp :states cursor $ assoc state :content value
                          (:err _) &unit
                        , &unit
                    space-x 8
                    button $ {} (:style ui/button) (:inner-text |Run)
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/DispatchOp $ -> Unit
                          -> Unit
                        println $ .unwrap $ get state :content
                    space-x 24
                    <> $ str "|Counter: " $ :counter store
                    space-x 8
                    button $ {} (:style ui/button) (:inner-text "|Inc counter")
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/DispatchOp $ -> Unit
                          -> Unit
                        d! $ app.schema/DispatchOp :inc
                  space-y 16
                  memo-comp-by :a comp-demo
                    decode-map-as (>> states :a) (Map respo.schema/CoordKey app.schema/StateValue)
                    , |A 10
                  memo-comp-by :a2 comp-demo
                    decode-map-as (>> states :a2) (Map respo.schema/CoordKey app.schema/StateValue)
                    , |A2 10
                  memo-comp-by :a3 comp-demo
                    decode-map-as (>> states :a3) (Map respo.schema/CoordKey app.schema/StateValue)
                    , |A3 10
                  memo-comp-by :a4 comp-demo
                    decode-map-as (>> states :a4) (Map respo.schema/CoordKey app.schema/StateValue)
                    , |A4 10
                  memo-comp-by :a5 comp-demo
                    decode-map-as (>> states :a5) (Map respo.schema/CoordKey app.schema/StateValue)
                    , |A5 10
                  :ui log-plugin
          :examples $ []
          :schema $ quote $ Fn app.schema/Store (-> respo.schema/Component) (:features :io :state)
        'comp-demo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-demo (states mark level)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List respo.schema/CoordKey
                state $ decode-map-as
                  .unwrap-or (get states :data)
                    {} $ :draft |
                  Map Tag String
                log-plugin $ let
                    cached-plugin $ memo-value-by cursor use-log
                      decode-map-as (>> states :demo) (Map respo.schema/CoordKey app.schema/StateValue)
                      , |DEMO
                  struct-match cached-plugin (LogPlugin plugin plugin)
                    _ invalid $ raise |Expected-LogPlugin
              println |Called: mark
              [] (:effect log-plugin)
                div
                  {} $ :style $ {}
                    :border $ str "|1px solid " $ hsl 0 0 90
                    :padding |8px
                  input $ {}
                    :value $ .unwrap $ get state :draft
                    :style ui/input
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp $ -> Unit
                        -> Unit
                      match
                        try-decode-map-as (:value e) (quote String)
                        (:ok value)
                          d! $ app.schema/DispatchOp :states cursor $ assoc state :draft value
                        (:err _) &unit
                      , &unit
                  <> $ str "|This is a demo: " mark
                  pre $ {}
                    :style $ {}
                      :background $ hsl 0 0 95
                      :padding "|4px 8px"
                    :inner-text $ trim $ format-cirru-edn state
                  ; if (> level 10)
                    comp-demo
                      decode-map-as (>> states level) (Map respo.schema/CoordKey app.schema/StateValue)
                      str |M- level
                      dec level
                  :ui log-plugin
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue) String Number (-> respo.schema/Component) (:features :io :state) (:open :reflect)
        'effect-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-log (mark) (action el at?)
            js-ffi.browser/console-log! $ str-spaced "|Effect happen:" mark action
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Effect) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |constructs-typed-effect)
            :code $ quote $ assert= :effect-log
              :name $ effect-log |demo
        'use-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn use-log (states mark)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List respo.schema/CoordKey
                state $ decode-map-as
                  .unwrap-or (get states :data)
                    {} $ :draft |
                  Map Tag String
              LogPlugin :ui
                div ({})
                  <> $ str "|LOG ::: " mark "| :: " $ .unwrap (get state :draft)
                  input $ {}
                    :value $ .unwrap $ get state :draft
                    :style ui/input
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/DispatchOp $ -> Unit
                        -> Unit
                      match
                        try-decode-map-as (:value e) (quote String)
                        (:ok value)
                          d! $ app.schema/DispatchOp :states cursor $ assoc state :draft value
                        (:err _) &unit
                      , &unit
                , :effect $ effect-log mark
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue) String (-> LogPlugin)
        'use-plugin $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn use-plugin (mark)
            div
              {} $ :style $ {}
                :border $ str "|1px solid " $ hsl 0 0 93
              <> $ str "|log ::: " mark
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Element)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require (respo-ui.core :as ui)
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input pre memo-comp-by memo-value-by
            respo.comp.space :refer $ space-x space-y
            app.config :refer $ dev?
            respo.util.format :refer $ hsl
            app.schema :refer $ LogPlugin
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev? true
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} $ :storage-key |workflow
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store schema/store
          :examples $ []
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *store $ updater @*store op
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/DispatchOp (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (calcit.js/load-console-formatter!)
            println "|Running mode:" $ if config/dev? |dev |release
            render-app!
            add-watch! *store :changes $ fn (store prev) (render-app!)
            println "|App started."
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            match (js-ffi.browser/query-selector |.app)
              (:none) (raise "|Missing .app mount target")
              (:some host) (respo.ffi.browser/narrow-element host)
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (clear-cache!) (remove-watch! *store :changes)
            add-watch! *store :changes $ fn (store prev) (render-app!)
            render-app!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ dbg $ comp-container @*store
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            app.config :as config
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'DispatchOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum DispatchOp
            :states (List respo.schema/CoordKey) (Map Tag String)
            :inc
          :examples $ []
          :schema $ quote EnumDef
        'LogPlugin $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LogPlugin (:ui respo.schema/Element) (:effect respo.schema/Effect)
          :examples $ []
          :schema $ quote StructDef
        'StateValue $ %{} 'CodeEntry
          :doc "|Text fields, cursor paths, and nested branches in the example state tree."
          :code $ quote $ defunion StateValue String (List respo.schema/CoordKey) (Map respo.schema/CoordKey app.schema/StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
            :counter Number
          :examples $ []
          :schema $ quote StructDef
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states
              {} $ :cursor $ []
              , :counter 0
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op)
            match op
              (:states cursor data)
                assoc store :states $ decode-map-as
                  update-state-tree (:states store) cursor data
                  Map respo.schema/CoordKey app.schema/StateValue
              (:inc)
                assoc store :counter $ inc $ :counter store
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/DispatchOp (-> app.schema/Store)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require $ respo.cursor :refer $ update-state-tree
