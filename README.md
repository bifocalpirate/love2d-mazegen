# Mazegen

A maze-generator using BFS and solver using A* search algorithm. Written in lua using love2d.

[![Screenshot](gensoltrack.gif)](gensoltrack.gif)

# About
I used some years old code based on codingtrain's p5.js maze generator implementation. I coded this in `lua` and `love2d` because I'm currently playing around with game development and building a base of knowledge from which I intend build something that's actually worth the time. 

Here I reimplemented the old javascript code in lua and implemeneted the A* search using roughly the same grid and cell data structure with minor updates exploting some of lua's features. I kept it as generic as possible for reusability in other projects.

In case you are wondering how the algorithm is animated read further. The usual implementations are to store un/visited nodes on a stack and exhaust the stack and only then return the path to the goal. Here instead of implementing the A* search as a function it is implemented as a class with a `step` function called at every frame which simply returns after each node is popped off the stack. 

The class preserves the search workspace allowing for handover to the `draw` function. 