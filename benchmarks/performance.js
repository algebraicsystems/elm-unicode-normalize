const { Elm } = require('../dist/bench-perf/performance.js');

const app = Elm.Performance.init();

app.ports.done.subscribe((results) => {
    console.log('\nBenchmark                                Runs / sec');
    console.log('---------------------------------------- ----------');

    for (const [name, ops] of results) {
        console.log(`${name.padEnd(40)} ${Math.round(ops).toLocaleString().padStart(10)}`);
    }

    process.exit(0);
});
