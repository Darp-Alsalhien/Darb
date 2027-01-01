/** Which of the five trees stands at each station: never the same twice in a row. */
export const treeOf = (station: number) => (station * 2 + Math.floor(station / 5)) % 5;
