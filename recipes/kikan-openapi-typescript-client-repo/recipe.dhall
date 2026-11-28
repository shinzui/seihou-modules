let fixed = \(name : Text) -> \(value : Text) ->
      { name
      , type = "text"
      , default = Some value
      , description = Some "Fixed for Kikan client repositories."
      , required = True
      , validation = Some ("^" ++ value ++ "$")
      }

in  { name = "kikan-openapi-typescript-client-repo"
    , version = Some "0.1.0"
    , description = Some "Scaffold a private Kikan OpenAPI TypeScript client repository under shinzui."
    , extends = Some
        { recipe = "openapi-typescript-client-repo"
        , source = None Text
        , versionRange = Some { minimum = "0.1.1", before = "0.2.0" }
        }
    , modules = [] : List { module : Text, vars : List { name : Text, value : Text } }
    , moduleOverrides =
      [ { module = "openapi-typescript-client-dir"
        , vars =
          [ { name = "git.githubOwner", value = "shinzui" }
          , { name = "git.githubVisibility", value = "private" }
          ]
        }
      ]
    , vars = [ fixed "git.githubOwner" "shinzui", fixed "git.githubVisibility" "private" ]
    , prompts = [] : List { var : Text, text : Text, when : Optional Text, choices : Optional (List Text) }
    }
