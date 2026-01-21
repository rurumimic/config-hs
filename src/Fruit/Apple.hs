{-# LANGUAGE OverloadedStrings #-}

module Fruit.Apple
  ( Config(..)
  , Options(..)
  , parseConfig
  , run
  )
where

import Data.Aeson (Object, Value(..), (.:))
import Data.Aeson.Types (Parser)
import Data.Text (Text)
import Fruit.Types (UnknownKeyPolicy, Warning(..), parseUnknownKeyPolicy, warnUnknownKeys)

data Options = Options
  { maxPrice :: Int
  , seasonOnly :: Bool
  }
  deriving (Eq, Show)

data Config = Config
  { color :: Text
  , sweetness :: Int
  , options :: Options
  }
  deriving (Eq, Show)

parseOptions :: UnknownKeyPolicy -> Object -> Parser (Options, [Warning])
parseOptions policy obj = do
  warnings <- warnUnknownKeys policy ["max_price", "season_only"] obj
  maxPrice <- obj .: "max_price"
  seasonOnly <- obj .: "season_only"
  pure (Options {maxPrice, seasonOnly}, warnings)

parseConfig :: Object -> Parser (Config, [Warning])
parseConfig obj = do
  policy <- parseUnknownKeyPolicy obj
  warnings <- warnUnknownKeys policy ["kind", "color", "sweetness", "options", "unknown_key_policy"] obj
  color <- obj .: "color"
  sweetness <- obj .: "sweetness"
  optionsVal <- obj .: "options"
  case optionsVal of
    Object optionsObj -> do
      (options, optionWarnings) <- parseOptions policy optionsObj
      pure (Config {color, sweetness, options}, warnings <> optionWarnings)
    _ -> fail "options must be an object"

run :: Config -> IO ()
run config =
  putStrLn $ "Running apple logic with config: " <> show config
