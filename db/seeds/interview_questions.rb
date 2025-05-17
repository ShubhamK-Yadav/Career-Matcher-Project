# frozen_string_literal: true

def interview_questions_data
  {
    "Programming" => [
      {
        content: "How do you approach debugging a complex issue in a program?",
        answer: "I start by reproducing the issue and checking logs or error messages. I then isolate the code involved and use techniques like breakpoints, logging, or step-through debugging to trace the flow. I also check recent changes, dependencies, and consult documentation or teammates if needed."
      },
      {
        content: "What is the difference between synchronous and asynchronous programming?",
        answer: "Synchronous programming runs tasks sequentially, blocking execution until each task completes. Asynchronous programming allows multiple operations to happen without waiting for each to finish, using callbacks, promises, or async/await. It's essential for handling I/O or network operations efficiently."
      },
      {
        content: "How do you handle performance bottlenecks in an application?",
        answer: "I use profiling tools to identify slow functions or database queries, then optimize those areas by simplifying code, reducing complexity, caching, or refactoring. In some cases, I also parallelize operations or move heavy tasks to background jobs."
      }
    ],
    "Data Structures" => [
      {
        content: "Describe the differences between a stack and a queue. Provide examples of real-world scenarios where each data structure would be used.",
        answer: "A stack uses LIFO (last-in, first-out), like an undo feature in a text editor. A queue uses FIFO (first-in, first-out), like tasks in a print queue. Stacks are great for recursive calls, queues for managing tasks in order."
      },
      {
        content: "What are the advantages of using a hash table?",
        answer: "Hash tables offer constant-time complexity for most insertions, deletions, and lookups, making them ideal for use cases like caches, dictionaries, or mapping user IDs to data."
      },
      {
        content: "When would you use a linked list over an array?",
        answer: "Linked lists are useful when you need frequent insertions or deletions in the middle of a collection without shifting elements. Arrays are better when you need fast indexed access and memory locality."
      }
    ],
    "Website Front End" => [
      {
        content: "What's your process for debugging front-end issues?",
        answer: "I inspect the element using browser dev tools, check the console for errors, and isolate the problem in HTML/CSS or JS. I also test cross-browser behavior and use responsive design tools to verify mobile compatibility."
      },
      {
        content: "What's the difference between relative and absolute positioning in CSS?",
        answer: "Relative positioning offsets an element from its normal position, while absolute positioning removes it from the document flow and positions it relative to its nearest positioned ancestor."
      },
      {
        content: "How do you improve web page load performance?",
        answer: "I reduce asset sizes, use lazy loading, minify CSS/JS, compress images, defer non-critical scripts, and leverage browser caching and CDNs. Tools like Lighthouse help identify bottlenecks."
      }
    ]
  }
end 