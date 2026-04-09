/**
 * Lambda loads `main.js` with `require()` and reads `exports.handler`.
 * Nest's default Webpack output is an IIFE that never assigns to the outer `module.exports`.
 * `library.type: 'commonjs2'` attaches the entry exports to `module.exports` for Node.
 */
module.exports = function (options) {
  return {
    ...options,
    output: {
      ...options.output,
      library: {
        type: 'commonjs2',
      },
    },
  };
};
