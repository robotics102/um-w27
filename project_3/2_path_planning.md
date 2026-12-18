---
layout: page
parent: Project 3
title: Path Planning
nav_order: 2
---

# Path Planning
{: .no_toc }
Project 3
{: .fs-6 .fw-300 }

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

## Instructions

This is the final checkpoint for the path planning project. You will implement functionality for a ```GridGraph``` which is a grid shaped graph over which you will search. You will then implement the breadth first search (BFS) search algorithm on this graph. Finally, you will initialize a ```GridGraph``` from your robot's SLAM map, run your algorithm to generate a path, and drive along this path. The code for initializing from the SLAM map and driving along the path is given. Your focus will be on path planning via graph search. Complete the following:

*Graph functionality*
- Implement the ```CellNode``` struct in ```include/path_planning/utils/graph_utils.h```.
- Modify the ```GridGraph``` struct in ```include/path_planning/utils/graph_utils.h``` to add a member variable storing information about the graph's nodes.
- Implement the ```initGraph()``` function in ```src/utils/graph_utils.cpp``` according to the header file ```include/path_planning/utils/graph_utils.h```.
- Implement the ```findNeighbors()``` function in ```src/utils/graph_utils.cpp``` according to the header file ```include/path_planning/utils/graph_utils.h```.
- Implement the ```getParent()``` function in ```src/utils/graph_utils.cpp``` according to the header file ```include/path_planning/utils/graph_utils.h```.

*Search functionality*
- Implement the ```breadthFirstSearch()``` function in ```src/graph_search/graph_search.cpp```.

*Running on the robot*
- No code changes are required. ```src/3_robot_plan_path.cpp``` already calls your ```breadthFirstSearch()``` and drives the robot along the resulting path. Once BFS works, follow the steps in [Testing](#testing) to run it on the robot.

### Code Overview

All code other than that in the planning in michigan folder is code for the main project. The folders are organized as follows:

- ```/build``` the folder for your build artifacts. Run executables and CTest here.
- ```/data``` files defining input maps and graphs to be loaded. The ```.map``` files in the top level are the maps you can plan on with ```nav_cli```. ```data/planning_in_michigan``` holds the graphs for the previous checkpoint and ```data/test``` holds maps used by the tests.
- ```/include``` header files for defining and documenting graph structures, graph functions, search functions, and utilities.
- ```/scripts``` Python scripts for dealing with maps. (You won't need to use these, unless you're making your own test map.)
- ```/src``` the source files for implementing graph structures, graph functions, search functions, and utilities.
- ```/test``` the source files for the public tests, built into an executable that can be run by CTest.

The first main feature of the codebase is to define a ```GridGraph``` struct that is similar to the ```Graph``` struct from before. The ```GridGraph``` is special because it is a graph that is designed to be initialized from a map built by the SLAM system. The map is a 2D grid of cells. 
Each cell stores an estimate of the "log likelihood of occupancy" as a signed 8 bit integer. If the cell almost certainly has no obstacles in it, it will have a value close to -128. If the cell almost certainly has an obstacle in it, it will have a value close to 127. If we pick a number between -128 and 127 as a cutoff, we can call all cells below unnoccupied and all cells above occupied. 
Storing this map as a graph with nodes for each cell and connections between each of the neighboring eight cells, we now have a graph that we can search over to find a path. This definition can be found in ```include/path_planning/utils/graph_utils.h```. Also in this file, are several functions for working with the graph, some of which you will implement.

The next main feature of the codebase is to define search algorithms on the graph. These will be functions that will take a starting location, goal location, and a graph struct, and then return a path on the graph struct. You will only be required to implement ```breadthFirstSearch()```. These functions are declared in ```include/path_planning/graph_search/graph_search.h``` and need to be implemented in ```src/graph_search/graph_search.cpp```.

During the implementation of these algorithms you will need to check whether a node in the graph is in collision before deciding whether to search over it. There are two functions for doing this, only one of which will work by default. The function ```checkCollision()``` is given in ```graph_utils.cpp``` and will work without modification. The function ```checkCollisionFast()``` is given, but will only work if a distance transform function is called before. Distance transform functions are only necessary to implement if you want to use ```checkCollisionFast()```, which is not required. 

## Expected Behavior

The expected behavior of each function and the expected usage of each struct should be apparent by the comments in the header files. Please take your time to read over the codebase to get a sense of how the code fits together. 

There are two important points to emphasize for the implmentation of breadth first search:
- The ```findNeighbors()``` function must return neighbors in a specific order, because the tests check the exact order. Go column by column from left to right (```i - 1```, then ```i```, then ```i + 1```), and within each column go from top to bottom (```j - 1```, then ```j```, then ```j + 1```). Skip the cell itself and any cell that is out of bounds. For example, in a map that is 5 cells wide, the neighbors of index 6 (cell ```i = 1, j = 1```) are ```{0, 5, 10, 1, 11, 2, 7, 12}```, and the neighbors of the corner index 0 are ```{5, 1, 6}```.
- The ```breadthFirstSearch()``` function should update the parent of a neighboring cell if the current cell provides a shorter path back to the starting cell. 

The BFS tests check that your path has the shortest possible length, starts and ends at the right cells, and only steps between unoccupied neighboring cells. They do not check the exact sequence of cells, since more than one shortest path can exist. There is also a test that checks your search returns an empty path when the goal can't be reached.

## Advanced Extensions

Advanced extensions are optional features which you may complete to explore this assignment further. They are not required and are not part of your grade. Complete them in ```src/graph_search/graph_search.cpp``` according to the header file ```include/path_planning/graph_search/graph_search.h```, alongside your ```breadthFirstSearch()```.

- Implement ```depthFirstSearch()```, which searches the graph using a stack instead of a queue.
- Implement ```getScore()``` in ```src/utils/graph_utils.cpp``` according to the header file ```include/path_planning/utils/graph_utils.h```. It should return the ```f_score``` stored on the ```CellNode``` at a given index. This is used by the already-implemented ```findLowestScore()```, which you'll need for ```aStarSearch()```.
- Implement ```aStarSearch()```, which searches the graph using the f-score (cost so far plus a heuristic) to prioritize which cell to expand next.

- For a further challenge, implement ```iterativeDeepeningSearch()```, which runs a depth-limited depth first search over and over, raising the depth limit each time until it reaches the goal.

```./nav_cli``` also lets you try these out directly: when it prompts ```Which algorithm would you like to use? [bfs, dfs, ids, astar]```, type ```dfs```, ```ids``` or ```astar``` instead of ```bfs``` to plan with your extension instead.

### Distance Transform

```checkCollisionFast()``` in ```include/path_planning/utils/graph_utils.h``` is given to you, but only produces correct results once ```graph.obstacle_distances``` has been filled in by a distance transform. As a further optional extension, implement one of the distance transform functions declared in ```include/path_planning/graph_search/distance_transform.h``` and defined in ```src/graph_search/distance_transform.cpp```:

- ```distanceTransformSlow()```, a brute force version that checks every cell against every occupied cell.
- ```distanceTransformManhattan()```, a faster two-pass approximation.
- ```distanceTransformEuclidean2D()``` (which calls ```distanceTransformEuclidean1D()``` on each row then each column), a faster two-pass version that is still exact.

Call one of these on your graph before planning to make ```checkCollisionFast()``` usable.

### Testing the Extensions

The test cases for these extensions exist in ```test_public.cpp``` but are disabled by default (their test suite names start with ```DISABLED_```) so they don't affect your grade on the base checkpoint. Run them with ```./test_public --gtest_also_run_disabled_tests``` in the ```/build``` directory.

## Testing

The functions ```findNeighbors()``` and ```breadthFirstSearch()``` can be tested with ```ctest --output-on-failure``` in the ```/build``` directory. To run only the tests for this checkpoint, run ```ctest -R "FindNeighbors|BFS" --output-on-failure```.

It is highly encouraged to debug your code by running ```./nav_cli``` in the ```build``` directory. This will ask for an input map file, a start and goal cell, and which algorithm to use. Provide the map as ```../data/MAP_NAME.map``` for one of the given maps in the ```/data``` folder, and ```bfs``` for the algorithm unless you've completed one of the advanced extensions above. The executable will output a ```out.planner``` file with the path you planned. Upload the map and the planner file to the [navigation webapp](https://hellorob.org/nav-app/) to visualize your plan, which is extra helpful for debugging. You can also skip the prompts by passing everything on the command line: ```./nav_cli [map_file] [algorithm] [start_i] [start_j] [goal_i] [goal_j]```, for example ```./nav_cli ../data/maze3.map bfs 50 50 50 28```.

Once you are convinced ```breadthFirstSearch()``` is working, you are ready to test on the robot. Make sure you have followed the [Setting Up a Repository](https://robotics102.org/um-w27/workflows/setting_up_repo.html) guide and have cloned an updated version of your code onto the robot. Next complete the following on your robot.
- Navigate to the root directory of your project code with ```cd```.
- Configure your code with ```cmake -B build -DMBOT=ON```.
- Build your code with ```cmake --build build```.
- Move into the build directory ```cd build```.
- Make sure you have a map of your environment and the robot is localized in it. ```robot_plan_path``` reads the robot's current SLAM pose as the start of the path.
- Run ```./robot_plan_path [path_to_map_file] [goal_x] [goal_y]```, giving the map file the robot is localized in (for example ```/home/mbot/current.map```) and the goal position in meters. If you leave off the goal, the program will prompt you for it.
- The program drives the robot along your path and writes an ```out.planner``` file, which you can upload to the [navigation webapp](https://hellorob.org/nav-app/) with your map to visualize the plan.
