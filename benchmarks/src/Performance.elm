module Performance exposing (suite)

import Bench exposing (Benchmark)
import Unicode.Normalize exposing (Form(..), normalize)


suite : Benchmark
suite =
    Bench.describe "Unicode.Normalize"
        [ benchInput "ASCII" "The quick brown fox jumps over the lazy dog"
        , benchInput "Already NFC" "Café résumé naïve — 東京 テスト 한국어"
        , benchInput "Decomposed" "Café résumé naïve"
        , benchInput "Compatibility" "ﬁ ﬂ ① ② ² ｶﾀｶﾅ"
        ]


benchInput : String -> String -> Benchmark
benchInput label input =
    Bench.describe label
        [ Bench.benchmark "NFC" (\_ -> normalize NFC input)
        , Bench.benchmark "NFD" (\_ -> normalize NFD input)
        , Bench.benchmark "NFKC" (\_ -> normalize NFKC input)
        , Bench.benchmark "NFKD" (\_ -> normalize NFKD input)
        ]
