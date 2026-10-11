-- | Consult the atlas — every list and map asked whether the situation is
-- an instance of its item type, the ones that hold handed back as
-- instruments, and /none/ a legal answer that names a territory to grow.
--
-- The catalog stores its information in denominators, partitions, orders,
-- and gates (README). A plan or brainstorm that never opens the atlas
-- samples the mode of the model's training distribution; this module is
-- the door in. Give it a situation and it returns the lists whose item type
-- the situation belongs to, each rendered as something to /use/: an axis to
-- stand on, members to check off, edges to walk, probes already written as
-- small experiments.
--
-- Routing is judgment, not retrieval. Each list's @of@ sentence becomes a
-- yes/no over the situation and all of them go to @judge@ (typed-judgment:
-- one prefill pass per question, no generation) in one call; a map that
-- holds is then asked which of its members is the mechanism at work, with
-- none-of-these allowed. A lexical router cannot say no — on sixteen real
-- situations it returned two maps every time while the honest answer was
-- none (corpus/baseline-2026-10-02) — and the catalog's precision is the
-- point: most situations are instances of none of its maps, and the ones
-- that fire nothing are where the catalog grows next (@widen@).
--
-- Only the grown tier is asked by default: its @of@ sentences are item-type
-- definitions the @check@ gate admitted, and a definition can be asked.
-- Canon lists carry Gunkel's chart titles — "emotions", "96 known
-- illusions" — and a title cannot be asked; put to the judge it reads as
-- topical relevance and fires on everything. @--tier canon@ asks them
-- anyway, for a reader who wants that.
--
-- > ideonomy consult "raising a seed round with four months of cash"
-- > ideonomy consult --file plan.md --frame audit
-- > ideonomy consult --from-residue mywork      # what last session left open
-- > ideonomy consult --file plan.md --frame audit --model 'claude -p {prompt}'
--
-- Exit 1 when nothing holds, so the gap is a signal a pipeline can read.
module Ideonomy.Consult
  ( handle
  , Instrument (..), instrument
  , Atlas, atlas, atlasSize
  , request, judgments, memberRequest, memberJudgment, consult
  , render, renderAudit
  , cli
  ) where

import Data.Char (isSpace)
import Data.List (isPrefixOf, sortOn)
import qualified Data.Map.Strict as M
import Data.Ord (Down (..))
import qualified Ideonomy.Canon as Canon
import Ideonomy.Cli (flag, opt, parseArgs, positionals, usage)
import Ideonomy.Json ((!?), asArray, asInt, asNumber, asString)
import qualified Ideonomy.Json as J
import Ideonomy.List (Ideolist (..))
import Ideonomy.Models (command, mkCommand)
import qualified Ideonomy.Residue as R
import Ideonomy.Util (joinWith, roundTo, strip)
import System.Exit (ExitCode (..), exitWith)
import System.Process (proc, readCreateProcessWithExitCode)

-- | The memorable name in front of an item's mechanism sentence; canon
-- items carry no colon and are returned whole (clipped to 60).
handle :: String -> String
handle item = case break (== ':') item of
  (h, ':' : _) | length h <= width -> strip h
  _ | length item <= width -> item
    | otherwise -> stripEnd (take (width - 1) item) ++ "…"
  where
    width = 60
    stripEnd = reverse . dropWhile isSpace . reverse

-- ------------------------------------------------------------- instruments

data Instrument = Instrument
  { name :: String
  , tier :: String
  , kind :: String
  , of_ :: String
  , holds :: Double                          -- ^ P(the situation is an instance), once asked
  , member :: Maybe (String, Double, Double) -- ^ (handle, its P, P none-of-these) for a map that holds
  , axis :: String
  , axisNote :: String
  , members :: [(String, String)]            -- ^ (handle, full item text)
  , edges :: [(String, String, String)]      -- ^ (from handle, to handle, label)
  , probes :: [(String, String, String)]     -- ^ (horizon, handle, next question)
  , questions :: [String]                    -- ^ first question, changed question
  , limits :: [String]
  , fences :: [(String, String, String)]     -- ^ (neighbour, kind, rule): where a neighbour takes over
  } deriving (Eq, Show)

instrument :: Ideolist -> Instrument
instrument l = Instrument
  { name = l.name
  , tier = field "tier" "session" src
  , kind = field "kind" "list" src
  , of_ = l.of_
  , holds = 0
  , member = Nothing
  , axis = field "axis" "" ser
  , axisNote = field "note" "" ser
  , members = [(handle it, it) | it <- l.items]
  , edges = [ (handle (field "from" "" e), handle (field "to" "" e), field "label" "" e)
            | e <- map Just (arr "relations" src) ]
  , probes = [ (field "horizon" "" p, handle (field "item" "" p), field "next_question" "" p)
             | p <- map Just (arr "priorities" src) ]
  , questions = [q | k <- ["first_question", "changed_question"], Just q <- [nonEmpty (field k "" ex)]]
  , limits = boundary (src >>= (!? "boundary_claim"))
  , fences = [ (field "to" "" f, field "kind" "" f, field "rule" "" f) | f <- map Just (arr "fences" src) ]
  }
  where
    src = l.source
    ser = src >>= (!? "seriation")
    ex = src >>= (!? "exploration")
    field k d v = maybe d id (v >>= (!? k) >>= asString)
    arr k v = maybe [] asArray (v >>= (!? k))
    nonEmpty s = if null s then Nothing else Just s
    -- Python's list(x or []): a list of strings, a dict's keys, or a
    -- string's characters. Kept as the Python does it.
    boundary = \case
      Just (J.Array xs) -> [s | J.String s <- xs]
      -- a claim written as one sentence, or as {universe, excluded, ...}
      Just (J.Object kvs) -> [v | (_, J.String v) <- kvs]
      Just (J.String s) -> [s]
      _ -> []

-- | The whole catalog, both provenance tiers.
type Atlas = [Instrument]

atlas :: IO Atlas
atlas = do
  canon <- Canon.lists Canon.Canon
  grown <- Canon.lists Canon.Grown
  pure (map instrument (canon ++ grown))

atlasSize :: Atlas -> Int
atlasSize = length

-- ---------------------------------------------------------------- judgment

-- | One @judge@ request: the situation as the shared state, one yes/no per
-- instrument, its @of@ sentence as the question.
request :: Atlas -> String -> J.Value
request insts situation = J.obj
  [ ("state", J.str situation)
  , ("questions", J.Array
      [ J.obj [("id", J.str i.name), ("type", J.str "noul"), ("text", J.str (ask i))] | i <- insts ]) ]
  where ask i = "This situation contains an instance of the following: " ++ i.of_

-- | The (id, P) pairs of a @judge@ reply.
judgments :: J.Value -> Either String [(String, Double)]
judgments v = case v !? "answers" of
  Just (J.Array as) -> traverse one as
  _ -> Left "judge reply carries no answers"
  where
    one a = case (a !? "id" >>= asString, a !? "p" >>= asNumber) of
      (Just i, Just x) -> Right (i, x)
      _ -> Left ("judge answer lacks id or p: " ++ J.render a)

-- | For an instrument that holds: which member is the mechanism at work, with
-- none-of-these allowed. The quality tier, since the choice is wide.
memberRequest :: Instrument -> String -> J.Value
memberRequest inst situation = J.obj
  [ ("state", J.str situation)
  , ("tier", J.str "quality")
  , ("questions", J.Array [ J.obj
      [ ("id", J.str "member"), ("type", J.str "choice")
      , ("text", J.str "Which of these is the mechanism at work in the situation? Each option is one way the phenomenon happens.")
      , ("options", J.list [take 400 t | (_, t) <- inst.members]) ] ]) ]

-- | (handle of the winning member, its P, P none-of-these).
memberJudgment :: Instrument -> J.Value -> Either String (String, Double, Double)
memberJudgment inst v = case v !? "answers" of
  Just (J.Array [a])
    | Just ix <- a !? "top_index" >>= asInt
    , Just none <- a !? "none_p" >>= asNumber
    , Just x <- (a !? "dist") >>= \d -> lookupAt ix (asArray d) >>= asNumber
    , Just (h, _) <- lookupAt ix inst.members
    -> Right (h, x, none)
  _ -> Left ("judge member reply malformed for " ++ inst.name ++ ": " ++ J.render v)
  where
    lookupAt i xs = case drop i xs of
      (y : _) | i >= 0 -> Just y
      _ -> Nothing

-- | Shell out to @judge@ (typed-judgment), one request per line, one reply
-- per line; an exception for any transport or parse failure. Boot
-- libraries have no HTTP client and @judge@ owns its own transport.
judge :: [J.Value] -> IO [J.Value]
judge [] = pure []
judge reqs = do
  (code, out, err) <- readCreateProcessWithExitCode (proc "judge" ["--jsonl"]) (unlines (map J.render reqs))
  case code of
    ExitSuccess -> either (\e -> ioError (userError ("judge: reply is not JSON: " ++ e))) pure
                     (traverse J.parse (filter (not . null . strip) (lines out)))
    ExitFailure n -> ioError (userError ("judge: exit " ++ show n ++ ": " ++ take 500 (strip (err ++ out))))

-- | Ask every instrument whether the situation is an instance of it, then
-- ask every holding instrument for its member. Returns the instruments that hold
-- at or above @hold@, by P descending, and the three nearest below it.
consult :: Atlas -> String -> Double -> IO ([Instrument], [Instrument])
consult insts situation hold = do
  reply <- judge [request insts situation] >>= \case
    [r] -> pure r
    rs -> ioError (userError ("judge: expected one reply, got " ++ show (length rs)))
  ps <- either (ioError . userError) pure (M.fromList <$> judgments reply)
  let scored = sortOn (Down . (.holds)) [i { holds = x } | i <- insts, Just x <- [M.lookup i.name ps]]
      (holding, rest) = span ((>= hold) . (.holds)) scored
      maps = [i | i <- holding, not (null i.members)]
  replies <- judge [memberRequest m situation | m <- maps]
  found <- either (ioError . userError) pure (sequence [memberJudgment m r | (m, r) <- zip maps replies])
  let byName = M.fromList (zip (map (.name) maps) found)
  pure ([i { member = M.lookup i.name byName } | i <- holding], take 3 rest)

-- ---------------------------------------------------------------- rendering

showP :: Double -> String
showP = J.render . J.dbl . roundTo 2

nearest :: [Instrument] -> String
nearest near = joinWith ", " [i.name ++ " " ++ showP i.holds | i <- near]

render :: Bool -> Instrument -> String
render full inst = joinWith "\n" $
  [ "=== " ++ inst.name ++ "  [" ++ inst.tier ++ " " ++ inst.kind ++ "; holds " ++ showP inst.holds ++ "]"
  , "of: " ++ inst.of_ ]
  ++ (case inst.member of
        Just (h, x, none)
          | none < 0.9 -> ["member: " ++ h ++ "  (" ++ showP x ++ "; none-of-these " ++ showP none ++ ")"]
          | otherwise -> ["member: none of these holds (none-of-these " ++ showP none ++ "); nearest " ++ h ++ " " ++ showP x]
        Nothing -> [])
  ++ (if null inst.axis then [] else
      [ "axis: " ++ inst.axis
      , "  Place the situation on this axis before reading the members: the neighbors of that stop are what to expect next." ])
  ++ ["members (" ++ show (length inst.members) ++ "):"]
  ++ ["  " ++ mark h ++ " " ++ (if full then t else h) | (h, t) <- inst.members]
  ++ (if null inst.edges then [] else
      "edges (what a move recruits or forecloses):"
      : ["  " ++ x ++ " -> " ++ y ++ ": " ++ lb | (x, y, lb) <- inst.edges])
  ++ (if null inst.probes then [] else
      "probes (the cheapest discriminating experiment already written):"
      : ["  [" ++ horizon ++ "] " ++ h ++ ": " ++ q | (horizon, h, q) <- inst.probes])
  ++ (case inst.limits of
        (lim : _) -> ["limit: " ++ lim]
        [] -> [])
  ++ (if null inst.fences then [] else
      "fences (where a neighbouring map takes the case):"
      : ["  -> " ++ n ++ " (" ++ k ++ "): " ++ r | (n, k, r) <- inst.fences])
  where
    mark h = case inst.member of
      Just (h', _, none) | h' == h && none < 0.9 -> ">"
      _ -> "-"

-- | The coverage frame: every member of every chosen map gets a label, or
-- the audit is declared partial. Zero unlabeled elements is the gate.
renderAudit :: [Instrument] -> String -> String
renderAudit insts situation = joinWith "\n" $
  [ "COVERAGE AUDIT"
  , "Situation:", strip situation, ""
  , "For each map below, label EVERY member exactly once:"
  , "  present   — the plan contains or assumes this mechanism (say where)"
  , "  ruled-out — it cannot apply here (say why)"
  , "  unlabeled — you could not decide (say what would decide it)"
  , "Then walk each edge whose `from` member is present and state the \
    \consequence the plan did not. Finish with: zero unlabeled, or the \
    \word PARTIAL and the count.", "" ]
  ++ concat
    [ ("--- " ++ inst.name ++ ": " ++ inst.of_)
      : ["[ ] " ++ h ++ " — " ++ rest h t | (h, t) <- inst.members]
      ++ ["edge " ++ x ++ " -> " ++ y ++ ": " ++ lb | (x, y, lb) <- inst.edges]
      ++ [""]
    | inst <- insts ]
  where
    rest h t
      | h `isPrefixOf` t = dropWhile (`elem` ": ") (drop (length h) t)
      | otherwise = t

-- ---------------------------------------------------------------------- CLI

usageLine :: String
usageLine = "usage: ideonomy consult [SITUATION] [--file PATH] [--hold 0.5] [--tier grown|canon|all] [--kind all|list|map] [--full] [--frame instrument|audit] [--from-residue TOPIC] [--store PATH] [--model CMD]"

-- | @ideonomy consult [SITUATION] [--file PATH] [--hold 0.5]
-- [--tier grown|canon|all] [--kind all|list|map] [--full]
-- [--frame instrument|audit] [--from-residue TOPIC] [--store PATH] [--model CMD]@
cli :: [String] -> IO ()
cli argv = do
  let a = parseArgs ["full"] ["file", "hold", "tier", "kind", "frame", "from-residue", "store", "model"] argv
      choice n allowed = case opt n a of
        Nothing -> pure Nothing
        Just v | v `elem` allowed -> pure (Just v)
               | otherwise -> usage ("error: --" ++ n ++ " must be one of " ++ joinWith ", " allowed ++ "\n" ++ usageLine)
      asFilter = (>>= \v -> if v == "all" then Nothing else Just v)
  tier' <- asFilter . Just . maybe "grown" id <$> choice "tier" ["grown", "canon", "all"]
  kind' <- asFilter <$> choice "kind" ["all", "list", "map"]
  frame <- maybe "instrument" id <$> choice "frame" ["instrument", "audit"]
  hold <- case opt "hold" a of
    Nothing -> pure 0.5
    Just s | [(x, "")] <- reads s, x >= 0, x <= 1 -> pure x
           | otherwise -> usage ("error: --hold must be a probability\n" ++ usageLine)
  positional <- case positionals a of
    [] -> pure ""
    [s] -> pure s
    _ -> usage usageLine
  insts <- filter (\i -> maybe True (== i.tier) tier' && maybe True (== i.kind) kind') <$> atlas
  let gap near = "nothing in the atlas holds this (" ++ show (length insts) ++ " asked); nearest: "
                 ++ nearest near ++ " — a territory to grow"
  case opt "from-residue" a of
    Just topic -> do
      let path = R.storePath (opt "store" a) (Just topic)
      led <- R.load path >>= either (ioError . userError . ((path ++ ": ") ++)) pure
      let open = [r | (_, r) <- led.residue, r.status == R.Open]
      if null open
        then putStrLn ("no open residue in " ++ path) >> exitWith (ExitFailure 1)
        else mapM_ (\r -> do
          (found, near) <- consult insts r.text hold
          putStrLn ("residue " ++ r.id_ ++ " [" ++ R.kindName r.kind ++ "]: " ++ r.text)
          mapM_ (\inst -> putStrLn ("  -> " ++ inst.name ++ " " ++ showP inst.holds ++ ": " ++ inst.of_)) found
          if null found then putStrLn ("  -> " ++ gap near) else pure ()
          putStrLn "") open
    Nothing -> do
      situation <- maybe (pure positional) readFile (opt "file" a)
      if null (strip situation) then usage ("error: give a situation, --file, or --from-residue\n" ++ usageLine) else pure ()
      (found, near) <- consult insts situation hold
      if null found
        then putStrLn (gap near) >> exitWith (ExitFailure 1)
        else do
          let text = if frame == "audit" then renderAudit found situation
                     else joinWith "\n\n" (map (render (flag "full" a)) found)
          case opt "model" a of
            Just cmd -> command (mkCommand cmd "") text >>= putStrLn
            Nothing -> putStrLn text
