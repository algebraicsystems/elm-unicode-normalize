module Performance exposing (suite)

import Bench exposing (Benchmark)
import Unicode.Normalize exposing (Form(..), normalize)


suite : Benchmark
suite =
    Bench.describe "Unicode.Normalize"
        (List.concatMap sized inputs)


inputs : List ( String, String )
inputs =
    [ ( "ASCII", "The quick brown fox jumps over the lazy dog. " )
    , ( "Latin NFC", "Café résumé naïve " )
    , ( "Latin NFD", "Café résumé naïve " )
    , ( "CJK", "東京の天気は晴れです。" )
    , ( "Hangul syllables", "한국어 " )
    , ( "Hangul jamo", "한국 " )
    , ( "Reordering", "q̣̇ á̖ " )
    , ( "Compatibility", "ﬁ ﬂ ① ② ² ｶﾀｶﾅ " )
    , ( "Astral", "😀 𝐀𝐁𝐂 𝅗𝅥 " )
    ]


sized : ( String, String ) -> List Benchmark
sized ( label, unit ) =
    [ benchInput (label ++ ", short") unit
    , benchInput (label ++ ", long") (String.repeat 100 unit)
    ]
