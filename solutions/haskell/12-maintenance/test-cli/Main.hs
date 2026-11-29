-- | End-to-end tests: run the slug executable that cabal builds for the
-- tests (see build-tool-depends) and check its output and exit codes.
module Main (main) where

import Data.List (isInfixOf)
import GHC.IO.Encoding (setLocaleEncoding, utf8)
import System.Environment (getEnvironment)
import System.Exit (ExitCode (..))
import System.Process (CreateProcess (..), proc, readCreateProcessWithExitCode)
import Test.Hspec

-- | Run slug with these arguments and standard input.
slug :: [String] -> String -> IO (ExitCode, String, String)
slug = slugWithEnv []

-- | Run slug with these environment variables, arguments and standard input.
-- SLUG_* variables from the environment of the tests are removed, so that
-- they can't change the results.
slugWithEnv :: [(String, String)] -> [String] -> String -> IO (ExitCode, String, String)
slugWithEnv vars args input = do
  env <- filter ((`notElem` ["SLUG_SEP", "SLUG_MAX"]) . fst) <$> getEnvironment
  readCreateProcessWithExitCode (proc "slug" args) {env = Just (vars ++ env)} input

-- | Expect a successful run with this output.
succeeds :: [String] -> String -> String -> Expectation
succeeds args input output = slug args input `shouldReturn` (ExitSuccess, output, "")

-- | Expect a usage error (exit code 2) whose message contains this text.
usageError :: [String] -> String -> Expectation
usageError args message = do
  (code, out, err) <- slug args ""
  code `shouldBe` ExitFailure 2
  out `shouldBe` ""
  err `shouldSatisfy` (message `isInfixOf`)

main :: IO ()
main = do
  setLocaleEncoding utf8 -- for the pipes to and from slug
  hspec $ do
    describe "arguments" $ do
      it "slugifies an argument" $
        succeeds ["Hello, World!"] "" "hello-world\n"
      it "joins several arguments with a space" $
        succeeds ["Hello", "big", "World"] "" "hello-big-world\n"
      it "transliterates non-ASCII letters" $
        succeeds ["Crème Brûlée"] "" "creme-brulee\n"

    describe "standard input"
      $ it "slugifies each line"
      $ succeeds [] "First post\nCrème Brûlée\n\nDon't Panic\n" "first-post\ncreme-brulee\n\ndon-t-panic\n"

    describe "options" $ do
      it "accepts --sep, --max and --keep-case" $
        succeeds ["--sep", "_", "--max", "9", "--keep-case", "One Two Three"] "" "One_Two\n"
      it "accepts the short forms" $
        succeeds ["-s", ".", "-m", "7", "-k", "One Two Three"] "" "One.Two\n"
      it "prints the version" $ do
        (code, out, _) <- slug ["--version"] ""
        code `shouldBe` ExitSuccess
        out `shouldStartWith` "slug "

    describe "usage errors exit with code 2" $ do
      it "rejects a letter as separator" $
        usageError ["--sep", "x", "text"] "invalid separator"
      it "rejects a separator of two characters" $
        usageError ["--sep=ab", "text"] "single character"
      it "rejects a non-numeric maximum" $
        usageError ["--max", "ten", "text"] "--max"
      it "rejects a negative maximum" $
        usageError ["--max", "-1", "text"] "--max"
      it "rejects unknown options" $
        usageError ["--frobnicate"] "--frobnicate"

    describe "environment variables" $ do
      it "SLUG_SEP and SLUG_MAX set defaults" $
        slugWithEnv [("SLUG_SEP", "_"), ("SLUG_MAX", "9")] ["one two three"] ""
          `shouldReturn` (ExitSuccess, "one_two\n", "")
      it "flags override them" $
        slugWithEnv [("SLUG_SEP", "_"), ("SLUG_MAX", "3")] ["--sep", ".", "--max", "7", "one two"] ""
          `shouldReturn` (ExitSuccess, "one.two\n", "")
      it "ignores empty variables" $
        slugWithEnv [("SLUG_SEP", ""), ("SLUG_MAX", "")] ["one two"] ""
          `shouldReturn` (ExitSuccess, "one-two\n", "")
      it "rejects an invalid SLUG_SEP with exit code 2" $ do
        (code, _, err) <- slugWithEnv [("SLUG_SEP", "x")] ["one two"] ""
        code `shouldBe` ExitFailure 2
        err `shouldSatisfy` ("SLUG_SEP" `isInfixOf`)
      it "rejects an invalid SLUG_MAX with exit code 2" $ do
        (code, _, err) <- slugWithEnv [("SLUG_MAX", "ten")] ["one two"] ""
        code `shouldBe` ExitFailure 2
        err `shouldSatisfy` ("SLUG_MAX" `isInfixOf`)
