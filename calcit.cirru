
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |phlox/ |touch-control/
      :type-slots $ {}
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-container (store)
            container ({})
              text $ {} (:text |DEMO)
                :position $ [] 100 100
                :style $ {} $ :fill (hslx 0 0 80)
          :examples $ []
          :schema $ quote $ Fn app.schema/Store (-> phlox.schema/PhloxElement)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require $ phlox.core :refer $ hslx text container
    'app.config $ %{} 'FileEntry
      :defs $ {} $ 'site
        %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main.css) (:cdn-url |http://cdn.tiye.me/phlox/) (:title |Phlox) (:icon |http://cdn.tiye.me/logo/quamolit.png) (:storage-key |phlox)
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
            when
              and dev? $ match op
                (:states _ _) false
                _ true
              js/console.log |dispatch! op
            let
                gen-id $ js-cast nanoid $ Fn (-> String)
                op-id $ gen-id
                op-time $ decode-map-as (js/Date.now) 'Number
              reset! *store $ updater @*store op op-id op-time
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :js-ffi :state)
        'dispatch-phlox! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-phlox! (phlox-op)
            match phlox-op
              (:states cursor data-opt)
                match (phlox-cursor->cursor cursor)
                  (:none) (eprintln "|ignored phlox :states with invalid cursor" cursor)
                  (:some next-cursor)
                    match data-opt
                      (:none) (eprintln "|ignored phlox :states without payload" cursor)
                      (:some raw-data)
                        match (phlox-prop->state-value raw-data)
                          (:none) (eprintln "|ignored phlox :states with non-state payload" cursor)
                          (:some state-val)
                            dispatch! $ schema/Op :states next-cursor state-val
              (:op op-tag data-opt)
                match op-tag
                  :add-x $ dispatch! $ schema/Op :add-x
                  :toggle-keyboard $ dispatch! $ schema/Op :toggle-keyboard
                  :counted $ dispatch! $ schema/Op :counted
                  :tab $ match data-opt
                    (:some raw-tab)
                      match raw-tab
                        (Tag t)
                          dispatch! $ schema/Op :tab t
                        _ $ eprintln "|ignored :tab op with non-tag payload" raw-tab
                    (:none) (eprintln "|ignored :tab op without payload" op-tag)
                  _ $ eprintln "|unknown phlox op" op-tag
          :examples $ []
          :schema $ quote $ Fn phlox-schema/PhloxOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (; js/console.log PIXI)
            if dev? $ calcit.js/load-console-formatter!
            let
                font-ready! $ js-cast onFontReady $ Fn String
                  Fn $ -> Unit
                  -> Unit
              font-ready! "|Josefin Sans" $ fn () $ render-app!
            add-watch! *store :change $ fn (store prev) (render-app!)
            render-control!
            start-control-loop! 8 on-control-event
            println "|App Started"
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'phlox-cursor->cursor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox-cursor->cursor (cursor)
            let
                init $ assert-type ([]) (List schema/CursorKey)
              foldl cursor (Some init)
                fn (acc-opt k)
                  hint-fn $ Fn
                    Option $ List schema/CursorKey
                    , phlox-schema/PhloxChildKey $ ->
                      Option $ List schema/CursorKey
                  match acc-opt
                    (:none) None
                    (:some acc)
                      match (phlox-key->cursor-key k)
                        (:some ck)
                          Some $ append acc ck
                        (:none) None
          :examples $ []
          :schema $ quote $ Fn (List phlox-schema/PhloxChildKey)
            -> $ Option $ List schema/CursorKey
          :tests $ [] $ %{} 'TestEntry (:name |cursor-conversion)
            :code $ quote $ do
              assert= true $ .some? $ phlox-cursor->cursor
                assert-type ([] :panel |row 0) (List phlox-schema/PhloxChildKey)
              assert= None $ phlox-cursor->cursor $ assert-type ([] :panel true) (List phlox-schema/PhloxChildKey)
        'phlox-key->cursor-key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox-key->cursor-key (k)
            match k
              (Tag t)
                Some $ assert-type t schema/CursorKey
              (String s)
                Some $ assert-type s schema/CursorKey
              (Number n)
                Some $ assert-type n schema/CursorKey
              (Bool _) None
          :examples $ []
          :schema $ quote $ Fn phlox-schema/PhloxChildKey
            -> $ Option schema/CursorKey
          :tests $ [] $ %{} 'TestEntry (:name |key-conversion)
            :code $ quote $ do
              assert=
                Some $ assert-type :tab schema/CursorKey
                phlox-key->cursor-key $ assert-type :tab phlox-schema/PhloxChildKey
              assert=
                Some $ assert-type |row schema/CursorKey
                phlox-key->cursor-key $ assert-type |row phlox-schema/PhloxChildKey
              assert=
                Some $ assert-type 2 schema/CursorKey
                phlox-key->cursor-key $ assert-type 2 phlox-schema/PhloxChildKey
              assert= None $ phlox-key->cursor-key $ assert-type true phlox-schema/PhloxChildKey
        'phlox-prop->state-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox-prop->state-value (v)
            match v
              (Bool b)
                Some $ assert-type b schema/StateValue
              (Number n)
                Some $ assert-type n schema/StateValue
              (String s)
                Some $ assert-type s schema/StateValue
              (Tag t)
                Some $ assert-type t schema/StateValue
              (List xs)
                let
                    init $ assert-type ([]) (List schema/StateValue)
                    out-opt $ foldl xs (Some init)
                      fn (acc-opt item)
                        hint-fn $ Fn
                          Option $ List schema/StateValue
                          , phlox-schema/PhloxPropValue $ ->
                            Option $ List schema/StateValue
                        match acc-opt
                          (:none) None
                          (:some acc)
                            match (phlox-prop->state-value item)
                              (:some sv)
                                Some $ append acc sv
                              (:none) None
                  match out-opt
                    (:some out)
                      Some $ assert-type out schema/StateValue
                    (:none) None
              (Map m)
                let
                    init $ assert-type ({}) (Map schema/CursorKey schema/StateValue)
                    out-opt $ foldl (&map:to-list m) (Some init)
                      fn (acc-opt pair)
                        hint-fn $ Fn
                          Option $ Map schema/CursorKey schema/StateValue
                          Tuple phlox-schema/PhloxChildKey phlox-schema/PhloxPropValue
                          -> $ Option $ Map schema/CursorKey schema/StateValue
                        match acc-opt
                          (:none) None
                          (:some acc)
                            let[] (k val) pair $ match (phlox-key->cursor-key k)
                              (:none) None
                              (:some ck)
                                match (phlox-prop->state-value val)
                                  (:none) None
                                  (:some sv)
                                    Some $ assoc acc ck sv
                  match out-opt
                    (:some out)
                      Some $ assert-type out schema/StateValue
                    (:none) None
              (Option opt)
                match opt
                  (:some inner) (phlox-prop->state-value inner)
                  (:none) None
              (phlox-schema/PhloxHostObject _) None
              _ None
          :examples $ []
          :schema $ quote $ Fn phlox-schema/PhloxPropValue
            -> $ Option schema/StateValue
          :tests $ [] $ %{} 'TestEntry (:name |prop-conversion)
            :code $ quote $ do
              assert= true $ .some? $ phlox-prop->state-value (assert-type true phlox-schema/PhloxPropValue)
              assert= true $ .some? $ phlox-prop->state-value
                assert-type
                  Some $ assert-type |ok phlox-schema/PhloxPropValue
                  , phlox-schema/PhloxPropValue
              assert= None $ phlox-prop->state-value $ assert-type
                assert-type None $ Option phlox-schema/PhloxPropValue
                , phlox-schema/PhloxPropValue
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-phlox-caches!) (remove-watch! *store :change)
                add-watch! *store :change $ fn (store prev) (render-app!)
                render-app!
                replace-control-loop! 8 on-control-event
                let
                    hud-ok! $ js-cast hud! $ Fn String String (-> Unit)
                  hud-ok! |ok~ |Ok
              let
                  hud-err! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit)
                hud-err! |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! (comp-container @*store) dispatch-phlox! $ {}
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            phlox.core :refer $ render! clear-phlox-caches! on-control-event
            app.comp.container :refer $ comp-container
            app.schema :as schema
            phlox.config :refer $ dev?
            |nanoid :refer $ nanoid
            app.updater :refer $ updater
            |./font-ready.mjs :refer $ onFontReady
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            touch-control.core :refer $ render-control! start-control-loop! replace-control-loop!
            phlox.schema :as phlox-schema
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'CursorKey $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion CursorKey Tag String Number
          :examples $ []
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op (:add-x) (:tab Tag) (:toggle-keyboard) (:counted)
            :states (List app.schema/CursorKey) StateValue
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue Bool Number String Tag (List StateValue) (Map CursorKey StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store (:tab Tag) (:x Number) (:keyboard-on? Bool) (:counted Number)
            :states $ Map app.schema/CursorKey app.schema/StateValue
            :cursor $ List app.schema/CursorKey
          :examples $ []
          :schema $ quote StructDef
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :tab :drafts :x 0 :keyboard-on? false :counted 0 :states ({}) :cursor $ []
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'assoc-state-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn assoc-state-path (tree path data)
            if (empty? path) tree $ let
                k $ .unwrap $ first path
                rest-path $ rest path
              if (empty? rest-path) (assoc tree k data)
                let
                    branch $ match (.get tree k)
                      (:some existing)
                        match existing
                          (Map m) m
                          _ $ assert-type ({}) (Map app.schema/CursorKey app.schema/StateValue)
                      (:none)
                        assert-type ({}) (Map app.schema/CursorKey app.schema/StateValue)
                  assoc tree k $ assert-type (assoc-state-path branch rest-path data) app.schema/StateValue
          :examples $ []
          :schema $ quote $ Fn (Map app.schema/CursorKey app.schema/StateValue) (List app.schema/CursorKey) app.schema/StateValue
            -> $ Map app.schema/CursorKey app.schema/StateValue
          :tests $ [] $ %{} 'TestEntry (:name |nested-state-write)
            :code $ quote $ let
                empty-states $ assert-type ({}) (Map app.schema/CursorKey app.schema/StateValue)
                path $ assert-type ([] :panel |row 0 :data) (List app.schema/CursorKey)
                val $ assert-type |ready app.schema/StateValue
                updated $ assoc-state-path empty-states path val
                next-store $ updater app.schema/store
                  app.schema/Op :states
                    assert-type ([] :panel) (List app.schema/CursorKey)
                    , val
                  , |id-1 100
              assert= true $ not $ empty? updated
              assert= true $ not $ empty? (:states next-store)
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op _op-id _op-time)
            match op
              (:add-x)
                let
                    x $ :x store
                  assoc store :x $ if (> x 10) 0 $ + x 1
              (:tab tab) (assoc store :tab tab)
              (:toggle-keyboard)
                assoc store :keyboard-on? $ not $ :keyboard-on? store
              (:counted)
                assoc store :counted $ inc $ :counted store
              (:states cursor data)
                assoc store :states $ assoc-state-path (:states store)
                  conj cursor $ assert-type :data app.schema/CursorKey
                  , data
              (:hydrate-storage stored) stored
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
