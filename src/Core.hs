{-# LANGUAGE OverloadedStrings #-}

module Core
  ( AppConfig(..)
  , loadConfig
  )
where

import Data.Aeson (Value(..), (.:), (.:?))
import Data.Aeson.Types (Parser, parseEither)
import Data.Text (Text)
import Data.Yaml (decodeFileEither, prettyPrintParseException)
import Fruit (FruitConfig, Warning, parseFruitConfig)

data AppConfig = AppConfig
  { appName :: Maybe Text
  , version :: Maybe Text
  , fruit :: FruitConfig
  }
  deriving (Eq, Show)

parseAppConfig :: Value -> Parser (AppConfig, [Warning])
parseAppConfig (Object obj) = do
  appName <- obj .:? "app"
  version <- obj .:? "version"
  fruitValue <- obj .: "fruit"
  (fruitConfig, warnings) <- parseFruitConfig fruitValue
  pure (AppConfig {appName, version, fruit = fruitConfig}, warnings)
parseAppConfig _ = fail "config must be an object"

loadConfig :: FilePath -> IO (Either String (AppConfig, [Warning]))
loadConfig path = do
  result <- decodeFileEither path
  pure $ case result of
    Left err -> Left (prettyPrintParseException err)
    Right value ->
      case parseEither parseAppConfig value of
        Left err -> Left err
        Right config -> Right config
