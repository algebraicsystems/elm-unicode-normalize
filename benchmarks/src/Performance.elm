port module Performance exposing (main)

import Benchmark exposing (Benchmark)
import Benchmark.Reporting as Reporting exposing (Report(..))
import Benchmark.Status as Status
import Platform
import Task
import Trend.Linear
import Unicode.Normalize exposing (Form(..), normalize)


port done : List ( String, Float ) -> Cmd msg


main : Program () Benchmark Msg
main =
    Platform.worker
        { init = \_ -> ( suite, Task.perform Step (Benchmark.step suite) )
        , update = update
        , subscriptions = \_ -> Sub.none
        }


type Msg
    = Step Benchmark


update : Msg -> Benchmark -> ( Benchmark, Cmd Msg )
update (Step next) _ =
    if Benchmark.done next then
        ( next, done (collectResults "" (Reporting.fromBenchmark next)) )

    else
        ( next, Task.perform Step (Benchmark.step next) )


collectResults : String -> Report -> List ( String, Float )
collectResults prefix report =
    let
        join name =
            if String.isEmpty prefix then
                name

            else
                prefix ++ " / " ++ name
    in
    case report of
        Single name status ->
            [ ( join name, statusToOps status ) ]

        Series name items ->
            List.map (\( label, status ) -> ( join (name ++ " / " ++ label), statusToOps status )) items

        Group name children ->
            List.concatMap (collectResults (join name)) children


statusToOps : Status.Status -> Float
statusToOps status =
    case status of
        Status.Success _ trend ->
            Trend.Linear.predictX (Trend.Linear.line trend) 1000

        _ ->
            0


suite : Benchmark
suite =
    Benchmark.describe "Unicode.Normalize"
        [ benchInput "ASCII" "The quick brown fox jumps over the lazy dog"
        , benchInput "Already NFC" "Café résumé naïve — 東京 テスト 한국어"
        , benchInput "Decomposed" "Café résumé naïve"
        , benchInput "Compatibility" "ﬁ ﬂ ① ② ² ｶﾀｶﾅ"
        ]


benchInput : String -> String -> Benchmark
benchInput label input =
    Benchmark.describe label
        [ Benchmark.benchmark "NFC" (\_ -> normalize NFC input)
        , Benchmark.benchmark "NFD" (\_ -> normalize NFD input)
        , Benchmark.benchmark "NFKC" (\_ -> normalize NFKC input)
        , Benchmark.benchmark "NFKD" (\_ -> normalize NFKD input)
        ]
