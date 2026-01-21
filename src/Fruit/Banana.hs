{-# LANGUAGE OverloadedStrings #-}

module Fruit.Banana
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

newtype Options = Options
  { ripeness :: Double
  }
  deriving (Eq, Show)

data Config = Config
  { color :: Text
  , curvature :: Text
  , options :: Options
  }
  deriving (Eq, Show)

parseOptions :: UnknownKeyPolicy -> Object -> Parser (Options, [Warning])
parseOptions policy obj = do
  warnings <- warnUnknownKeys policy ["ripeness"] obj
  ripeness <- obj .: "ripeness"
  pure (Options {ripeness}, warnings)

parseConfig :: Object -> Parser (Config, [Warning])
parseConfig obj = do
  policy <- parseUnknownKeyPolicy obj
  warnings <- warnUnknownKeys policy ["kind", "color", "curvature", "options", "unknown_key_policy"] obj
  color <- obj .: "color"
  curvature <- obj .: "curvature"
  optionsVal <- obj .: "options"
  case optionsVal of
    Object optionsObj -> do
      (options, optionWarnings) <- parseOptions policy optionsObj
      pure (Config {color, curvature, options}, warnings <> optionWarnings)
    _ -> fail "options must be an object"

run :: Config -> IO ()
run config =
  putStrLn $ "Running banana logic with config: " <> show config
