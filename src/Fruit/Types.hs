{-# LANGUAGE OverloadedStrings #-}

module Fruit.Types
  ( UnknownKeyPolicy(..)
  , Warning(..)
  , parseUnknownKeyPolicy
  , warnUnknownKeys
  )
where

import Data.Aeson (Object, Value(..))
import Data.Aeson.Types (Parser)
import Data.Text (Text, pack)
import qualified Data.HashMap.Strict as HM

newtype Warning = Warning
  { warningMessage :: Text
  }
  deriving (Eq, Show)

data UnknownKeyPolicy
  = UnknownKeyError
  | UnknownKeyWarn
  deriving (Eq, Show)

parseUnknownKeyPolicy :: Object -> Parser UnknownKeyPolicy
parseUnknownKeyPolicy obj =
  case HM.lookup "unknown_key_policy" obj of
    Just (String "warn") -> pure UnknownKeyWarn
    Just (String "error") -> pure UnknownKeyError
    Just _ -> fail "unknown_key_policy must be 'warn' or 'error'"
    Nothing -> pure UnknownKeyError

warnUnknownKeys :: UnknownKeyPolicy -> [Text] -> Object -> Parser [Warning]
warnUnknownKeys policy knownKeys obj = do
  let unknownKeys = filter (`notElem` knownKeys) (HM.keys obj)
      renderKeys = pack (show unknownKeys)
  case (policy, unknownKeys) of
    (_, []) -> pure []
    (UnknownKeyError, _) ->
      fail $ "Unknown keys: " <> show unknownKeys
    (UnknownKeyWarn, _) ->
      pure [Warning {warningMessage = "Unknown keys: " <> renderKeys}]
