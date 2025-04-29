"use strict";

import Sigma from 'sigma';
import { MultiGraph } from 'graphology';
import forceAtlas2 from 'graphology-layout-forceatlas2';

document.addEventListener('DOMContentLoaded', () => {
    const graphElement = document.getElementById('career-graph');

    if (!graphElement) {
        console.error('Graph element not found');
        return;
    }

    const graphData = JSON.parse(graphElement.dataset.chartData);
    if (!graphData) {
        console.error('Graph data not found');
        return;
    }

    // Create a graphology graph instance
    const graph = new MultiGraph();

    // Add nodes to the graph
    graphData.nodes.forEach(node => {
        graph.addNode(node.id, { x: node.x, y: node.y, size: node.size, color: node.color, label: node.label });
    });

    // Add edges to the graph
    graphData.edges.forEach(edge => {
        graph.addEdge(edge.source, edge.target);
    });

    // Apply Force Atlas 2 layout with adjusted parameters
    const positions = forceAtlas2(graph, {
        iterations: 100,
        scalingRatio: 2,
        gravity: 1,
        preventOverlap: true 
    });

    graph.updateEachNodeAttributes((node, attributes) => {
        return {
            ...attributes,
            x: positions[node].x,
            y: positions[node].y
        };
    });

    // Initialize Sigma with the graphology graph instance
    new Sigma(graph, graphElement);
});