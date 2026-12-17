
import routes_data
from collections import deque

def validate_routes(routes):
    valid = {}
    stop_routes = {}

    for bus, stops in routes.items():
        clean_stops = []
        for stop in stops:
            stop = stop.strip()
            if stop == "":
                print(f"WARNING: Blank stop found {bus}")
                continue

            if stop in clean_stops:
                print(f"WARNING: Repeated stop '{stop}' in route {bus}")
                continue

            clean_stops.append(stop)

        valid[bus] = clean_stops

        for stop in clean_stops:

            if stop not in stop_routes:
                stop_routes[stop] = set()

            stop_routes[stop].add(bus)

    return valid, stop_routes


valid, stop_routes = validate_routes(routes_data.routes)

print("\nValidated Routes:")
print(valid)

print("\nStop to Routes:")
for stop, buses in stop_routes.items():
    print(stop, ":", buses)


def undirected_graph(valid):

    graph = {}

    for bus, stops in valid.items():
        for stop in stops:
            if stop not in graph:
                graph[stop] = set()

        for i in range(len(stops) - 1):

            current = stops[i]
            next_stop = stops[i + 1]

            graph[current].add(next_stop)
            graph[next_stop].add(current)

    return graph

graph = undirected_graph(valid)

def fewest_stops(a, b, graph):

    if a not in graph or b not in graph:
        return None

    if a == b:
        return [a]

    queue = deque([[a]])
    visited = {a}

    while queue:
        path = queue.popleft()
        current = path[-1]

        if current == b:
            return path

        for neighbour in graph[current]:

            if neighbour not in visited:

                visited.add(neighbour)

                new_path = path + [neighbour]
                queue.append(new_path)

    return None