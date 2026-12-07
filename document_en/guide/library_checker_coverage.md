# Library Checker coverage

[Library Checker](https://judge.yosupo.jp/) · [Pinned official source](https://github.com/yosupo06/library-checker-problems/tree/6a94d97d96c5857de0c4b2a96ff85b49062ce9d3)

Reviewed / 確認日: 2026-12-03; 265 official problems.

This table records verification programs found in the source tree. Presence is not an online AC certificate; absence does not prove that a library is missing. See the [AAL assessment](atcoder_algorithm_lectures_coverage.html) for reviewed priority topics.

| Problem | Verification source | Status |
|---|---|---|
| [addition_of_big_integers](https://judge.yosupo.jp/problem/addition_of_big_integers) | — | Unclassified |
| [addition_of_hex_big_integers](https://judge.yosupo.jp/problem/addition_of_hex_big_integers) | — | Unclassified |
| [division_of_big_integers](https://judge.yosupo.jp/problem/division_of_big_integers) | — | Unclassified |
| [division_of_hex_big_integers](https://judge.yosupo.jp/problem/division_of_hex_big_integers) | — | Unclassified |
| [multiplication_of_big_integers](https://judge.yosupo.jp/problem/multiplication_of_big_integers) | — | Unclassified |
| [multiplication_of_hex_big_integers](https://judge.yosupo.jp/problem/multiplication_of_hex_big_integers) | — | Unclassified |
| [bitwise_and_convolution](https://judge.yosupo.jp/problem/bitwise_and_convolution) | `src/verify/extra/math/yosupo_bitwise_or_convolution_test.nim`<br>`src/verify/extra/math/yosupo_bitwise_and_convolution_test.nim` | Runner present; certificate separate |
| [bitwise_xor_convolution](https://judge.yosupo.jp/problem/bitwise_xor_convolution) | — | Unclassified |
| [convolution_F_2_64](https://judge.yosupo.jp/problem/convolution_F_2_64) | — | Unclassified |
| [convolution_mod](https://judge.yosupo.jp/problem/convolution_mod) | `src/verify/convolution_test.nim`<br>`src/verify/extra/math/convolution_montgomery_test.nim` | Runner present; certificate separate |
| [convolution_mod_1000000007](https://judge.yosupo.jp/problem/convolution_mod_1000000007) | `src/verify/extra/math/arbitrary_mod_convolution_test.nim` | Runner present; certificate separate |
| [convolution_mod_2_64](https://judge.yosupo.jp/problem/convolution_mod_2_64) | — | Unclassified |
| [convolution_mod_large](https://judge.yosupo.jp/problem/convolution_mod_large) | — | Unclassified |
| [gcd_convolution](https://judge.yosupo.jp/problem/gcd_convolution) | — | Unclassified |
| [lcm_convolution](https://judge.yosupo.jp/problem/lcm_convolution) | — | Unclassified |
| [min_plus_convolution_concave_arbitrary](https://judge.yosupo.jp/problem/min_plus_convolution_concave_arbitrary) | — | Unclassified |
| [min_plus_convolution_convex_arbitrary](https://judge.yosupo.jp/problem/min_plus_convolution_convex_arbitrary) | — | Unclassified |
| [min_plus_convolution_convex_convex](https://judge.yosupo.jp/problem/min_plus_convolution_convex_convex) | — | Unclassified |
| [mul_mod2n_convolution](https://judge.yosupo.jp/problem/mul_mod2n_convolution) | — | Unclassified |
| [mul_modp_convolution](https://judge.yosupo.jp/problem/mul_modp_convolution) | — | Unclassified |
| [multivariate_convolution](https://judge.yosupo.jp/problem/multivariate_convolution) | — | Unclassified |
| [multivariate_convolution_cyclic](https://judge.yosupo.jp/problem/multivariate_convolution_cyclic) | — | Unclassified |
| [area_of_union_of_rectangles](https://judge.yosupo.jp/problem/area_of_union_of_rectangles) | — | Unclassified |
| [associative_array](https://judge.yosupo.jp/problem/associative_array) | `src/verify/map_test.nim` | Runner present; certificate separate |
| [deque](https://judge.yosupo.jp/problem/deque) | — | Unclassified |
| [deque_operate_all_composite](https://judge.yosupo.jp/problem/deque_operate_all_composite) | — | Unclassified |
| [double_ended_priority_queue](https://judge.yosupo.jp/problem/double_ended_priority_queue) | — | Unclassified |
| [dynamic_point_set_rectangle_affine_rectangle_sum](https://judge.yosupo.jp/problem/dynamic_point_set_rectangle_affine_rectangle_sum) | — | Unclassified |
| [dynamic_sequence_range_affine_range_sum](https://judge.yosupo.jp/problem/dynamic_sequence_range_affine_range_sum) | — | Unclassified |
| [line_add_get_min](https://judge.yosupo.jp/problem/line_add_get_min) | — | Unclassified |
| [majority_voting](https://judge.yosupo.jp/problem/majority_voting) | — | Unclassified |
| [ordered_set](https://judge.yosupo.jp/problem/ordered_set) | — | Unclassified |
| [persistent_queue](https://judge.yosupo.jp/problem/persistent_queue) | `src/verify/extra/structure/yosupo_persistent_queue_test.nim` | Runner present; certificate separate |
| [persistent_range_affine_range_sum](https://judge.yosupo.jp/problem/persistent_range_affine_range_sum) | — | Unclassified |
| [persistent_unionfind](https://judge.yosupo.jp/problem/persistent_unionfind) | `src/verify/extra/structure/yosupo_persistent_unionfind_test.nim` | Runner present; certificate separate |
| [point_add_range_sum](https://judge.yosupo.jp/problem/point_add_range_sum) | `src/verify/segtree_test.nim`<br>`src/verify/fenwick_tree_test.nim`<br>`src/verify/extra/structure/extra_segtree_test.nim` | Runner present; certificate separate |
| [point_add_rectangle_sum](https://judge.yosupo.jp/problem/point_add_rectangle_sum) | `src/verify/extra/structure/yosupo_point_add_rectangle_sum_2d_segtree_test.nim`<br>`src/verify/extra/structure/compressed_fenwicktree_2d_test.nim` | Runner present; certificate separate |
| [point_set_range_composite](https://judge.yosupo.jp/problem/point_set_range_composite) | `src/verify/extra/structure/yosupo_point_set_range_composite_reversible_splay_tree_test.nim` | Runner present; certificate separate |
| [point_set_range_composite_large_array](https://judge.yosupo.jp/problem/point_set_range_composite_large_array) | — | Unclassified |
| [point_set_range_frequency](https://judge.yosupo.jp/problem/point_set_range_frequency) | — | Unclassified |
| [point_set_range_sort_range_composite](https://judge.yosupo.jp/problem/point_set_range_sort_range_composite) | — | Unclassified |
| [predecessor_problem](https://judge.yosupo.jp/problem/predecessor_problem) | `src/verify/extra/structure/yosupo_predecessor_problem_test.nim` | Runner present; certificate separate |
| [queue_operate_all_composite](https://judge.yosupo.jp/problem/queue_operate_all_composite) | `src/verify/extra/structure/yosupo_queue_operate_all_composite_test.nim` | Runner present; certificate separate |
| [range_add_range_min](https://judge.yosupo.jp/problem/range_add_range_min) | — | Unclassified |
| [range_affine_point_get](https://judge.yosupo.jp/problem/range_affine_point_get) | — | Unclassified |
| [range_affine_range_sum](https://judge.yosupo.jp/problem/range_affine_range_sum) | `src/verify/lazy_segtree_dynamicmodint_test.nim`<br>`src/verify/lazy_segtree_test.nim`<br>`src/verify/extra/structure/yosupo_range_affine_range_sum_RBST_test.nim`<br>`src/verify/extra/structure/extra_lazy_segtree_test.nim`<br>`src/verify/extra/structure/yosupo_range_affine_range_sum_splay_tree_test.nim` | Runner present; certificate separate |
| [range_affine_range_sum_large_array](https://judge.yosupo.jp/problem/range_affine_range_sum_large_array) | — | Unclassified |
| [range_chmin_chmax_add_range_sum](https://judge.yosupo.jp/problem/range_chmin_chmax_add_range_sum) | `src/verify/extra/structure/yosupo_range_chmin_chmax_add_range_sum_test.nim` | Runner present; certificate separate |
| [range_kth_smallest](https://judge.yosupo.jp/problem/range_kth_smallest) | `src/verify/extra/structure/yosupo_range_kth_smallest_test.nim` | Runner present; certificate separate |
| [range_linear_add_range_min](https://judge.yosupo.jp/problem/range_linear_add_range_min) | — | Unclassified |
| [range_parallel_unionfind](https://judge.yosupo.jp/problem/range_parallel_unionfind) | — | Unclassified |
| [range_reverse_range_sum](https://judge.yosupo.jp/problem/range_reverse_range_sum) | — | Unclassified |
| [range_set_range_composite](https://judge.yosupo.jp/problem/range_set_range_composite) | — | Unclassified |
| [rectangle_add_point_get](https://judge.yosupo.jp/problem/rectangle_add_point_get) | — | Unclassified |
| [rectangle_sum](https://judge.yosupo.jp/problem/rectangle_sum) | — | Unclassified |
| [segment_add_get_min](https://judge.yosupo.jp/problem/segment_add_get_min) | — | Unclassified |
| [set_xor_min](https://judge.yosupo.jp/problem/set_xor_min) | — | Unclassified |
| [static_range_count_distinct](https://judge.yosupo.jp/problem/static_range_count_distinct) | — | Unclassified |
| [static_range_frequency](https://judge.yosupo.jp/problem/static_range_frequency) | — | Unclassified |
| [static_range_inversions_query](https://judge.yosupo.jp/problem/static_range_inversions_query) | — | Unclassified |
| [static_range_lis_query](https://judge.yosupo.jp/problem/static_range_lis_query) | — | Unclassified |
| [static_range_mode_query](https://judge.yosupo.jp/problem/static_range_mode_query) | — | Unclassified |
| [static_range_sum](https://judge.yosupo.jp/problem/static_range_sum) | — | Unclassified |
| [static_range_sum_with_upper_bound](https://judge.yosupo.jp/problem/static_range_sum_with_upper_bound) | — | Unclassified |
| [static_rectangle_add_rectangle_sum](https://judge.yosupo.jp/problem/static_rectangle_add_rectangle_sum) | — | Unclassified |
| [staticrmq](https://judge.yosupo.jp/problem/staticrmq) | `src/verify/extra/structure/yosupo_staticrmq_test.nim` | Runner present; certificate separate |
| [unionfind](https://judge.yosupo.jp/problem/unionfind) | `src/verify/dsu_test.nim` | Runner present; certificate separate |
| [unionfind_with_potential](https://judge.yosupo.jp/problem/unionfind_with_potential) | — | Unclassified |
| [unionfind_with_potential_non_commutative_group](https://judge.yosupo.jp/problem/unionfind_with_potential_non_commutative_group) | — | Unclassified |
| [bell_number](https://judge.yosupo.jp/problem/bell_number) | — | Unclassified |
| [binomial_coefficient](https://judge.yosupo.jp/problem/binomial_coefficient) | `src/verify/extra/math/binomial_coefficient_test.nim` | Runner present; certificate separate |
| [binomial_coefficient_prime_mod](https://judge.yosupo.jp/problem/binomial_coefficient_prime_mod) | — | Unclassified |
| [factorial](https://judge.yosupo.jp/problem/factorial) | — | Unclassified |
| [many_factorials](https://judge.yosupo.jp/problem/many_factorials) | — | Unclassified |
| [montmort_number_mod](https://judge.yosupo.jp/problem/montmort_number_mod) | — | Unclassified |
| [number_of_increasing_sequences_between_two_sequences](https://judge.yosupo.jp/problem/number_of_increasing_sequences_between_two_sequences) | — | Unclassified |
| [number_of_subsequences](https://judge.yosupo.jp/problem/number_of_subsequences) | — | Unclassified |
| [partition_function](https://judge.yosupo.jp/problem/partition_function) | — | Unclassified |
| [prefix_sum_of_binomial_coefficient](https://judge.yosupo.jp/problem/prefix_sum_of_binomial_coefficient) | — | Unclassified |
| [q_binomial_coefficient_prime_mod](https://judge.yosupo.jp/problem/q_binomial_coefficient_prime_mod) | — | Unclassified |
| [sharp_p_subset_sum](https://judge.yosupo.jp/problem/sharp_p_subset_sum) | `src/verify/extra/math/yosupo_sharp_p_subset_sum_test.nim` | Runner present; certificate separate |
| [stirling_number_of_the_first_kind](https://judge.yosupo.jp/problem/stirling_number_of_the_first_kind) | — | Unclassified |
| [stirling_number_of_the_first_kind_fixed_k](https://judge.yosupo.jp/problem/stirling_number_of_the_first_kind_fixed_k) | — | Unclassified |
| [stirling_number_of_the_first_kind_small_p_large_n](https://judge.yosupo.jp/problem/stirling_number_of_the_first_kind_small_p_large_n) | — | Unclassified |
| [stirling_number_of_the_second_kind](https://judge.yosupo.jp/problem/stirling_number_of_the_second_kind) | — | Unclassified |
| [stirling_number_of_the_second_kind_fixed_k](https://judge.yosupo.jp/problem/stirling_number_of_the_second_kind_fixed_k) | — | Unclassified |
| [stirling_number_of_the_second_kind_small_p_large_n](https://judge.yosupo.jp/problem/stirling_number_of_the_second_kind_small_p_large_n) | — | Unclassified |
| [all_furthest_neighbors](https://judge.yosupo.jp/problem/all_furthest_neighbors) | — | Unclassified |
| [closest_pair](https://judge.yosupo.jp/problem/closest_pair) | — | Unclassified |
| [convex_layers](https://judge.yosupo.jp/problem/convex_layers) | — | Unclassified |
| [count_points_in_triangle](https://judge.yosupo.jp/problem/count_points_in_triangle) | — | Unclassified |
| [euclidean_mst](https://judge.yosupo.jp/problem/euclidean_mst) | — | Unclassified |
| [furthest_pair](https://judge.yosupo.jp/problem/furthest_pair) | — | Unclassified |
| [manhattanmst](https://judge.yosupo.jp/problem/manhattanmst) | — | Unclassified |
| [minimum_enclosing_circle](https://judge.yosupo.jp/problem/minimum_enclosing_circle) | — | Unclassified |
| [sort_points_by_argument](https://judge.yosupo.jp/problem/sort_points_by_argument) | — | Unclassified |
| [static_convex_hull](https://judge.yosupo.jp/problem/static_convex_hull) | — | Unclassified |
| [assignment](https://judge.yosupo.jp/problem/assignment) | `src/verify/extra/graph/yosupo_assignment_problem_test.nim` | Runner present; certificate separate |
| [biconnected_components](https://judge.yosupo.jp/problem/biconnected_components) | — | Unclassified |
| [bipartite_edge_coloring](https://judge.yosupo.jp/problem/bipartite_edge_coloring) | — | Unclassified |
| [bipartite_independent_set](https://judge.yosupo.jp/problem/bipartite_independent_set) | — | Unclassified |
| [bipartitematching](https://judge.yosupo.jp/problem/bipartitematching) | `src/verify/extra/graph/yosupo_bipartite_matching_test.nim` | Runner present; certificate separate |
| [chordal_graph_recognition](https://judge.yosupo.jp/problem/chordal_graph_recognition) | — | Unclassified |
| [chromatic_number](https://judge.yosupo.jp/problem/chromatic_number) | — | Unclassified<br>[chromatic_number](../extra/graph/chromatic_number.html): An existing module is checked against a local oracle on all 1,100 simple graphs through five vertices. General exactness of the three-fixed-modulus test, a judge runner and online AC are separate qualifications. |
| [chromatic_polynomial](https://judge.yosupo.jp/problem/chromatic_polynomial) | — | Unclassified |
| [connected_components_of_complement_graph](https://judge.yosupo.jp/problem/connected_components_of_complement_graph) | — | Unclassified |
| [counting_c4](https://judge.yosupo.jp/problem/counting_c4) | — | Unclassified |
| [counting_eulerian_circuits](https://judge.yosupo.jp/problem/counting_eulerian_circuits) | — | Unclassified |
| [counting_spanning_tree_directed](https://judge.yosupo.jp/problem/counting_spanning_tree_directed) | — | Unclassified |
| [counting_spanning_tree_undirected](https://judge.yosupo.jp/problem/counting_spanning_tree_undirected) | — | Unclassified |
| [cycle_detection](https://judge.yosupo.jp/problem/cycle_detection) | `src/verify/extra/graph/yosupo_cycle_detection_test.nim` | Runner present; certificate separate |
| [cycle_detection_undirected](https://judge.yosupo.jp/problem/cycle_detection_undirected) | — | Unclassified |
| [directedmst](https://judge.yosupo.jp/problem/directedmst) | `src/verify/extra/graph/yosupo_directedmst_test.nim` | Runner present; certificate separate |
| [dominatortree](https://judge.yosupo.jp/problem/dominatortree) | — | Unclassified |
| [dynamic_graph_vertex_add_component_sum](https://judge.yosupo.jp/problem/dynamic_graph_vertex_add_component_sum) | — | Unclassified |
| [enumerate_cliques](https://judge.yosupo.jp/problem/enumerate_cliques) | — | Unclassified |
| [enumerate_triangles](https://judge.yosupo.jp/problem/enumerate_triangles) | — | Unclassified |
| [eulerian_trail_directed](https://judge.yosupo.jp/problem/eulerian_trail_directed) | — | Unclassified |
| [eulerian_trail_undirected](https://judge.yosupo.jp/problem/eulerian_trail_undirected) | — | Unclassified |
| [general_matching](https://judge.yosupo.jp/problem/general_matching) | `src/verify/extra/graph/yosupo_matching_on_general_graph_test.nim` | Runner present; certificate separate |
| [general_weighted_matching](https://judge.yosupo.jp/problem/general_weighted_matching) | — | Unclassified |
| [global_minimum_cut_of_dynamic_star_augmented_graph](https://judge.yosupo.jp/problem/global_minimum_cut_of_dynamic_star_augmented_graph) | — | Unclassified |
| [incremental_minimum_spanning_forest](https://judge.yosupo.jp/problem/incremental_minimum_spanning_forest) | — | Unclassified |
| [incremental_scc](https://judge.yosupo.jp/problem/incremental_scc) | — | Unclassified |
| [k_shortest_walk](https://judge.yosupo.jp/problem/k_shortest_walk) | — | Unclassified |
| [maximum_independent_set](https://judge.yosupo.jp/problem/maximum_independent_set) | `src/verify/extra/graph/yosupo_maximum_independent_set_test.nim` | Runner present; certificate separate<br>[maximum_independent_set](../extra/graph/maximum_independent_set.html): Repeated randomized greedy heuristic, without an optimality guarantee. A finite-trial star counterexample is retained; runner presence does not certify exact optimization. |
| [min_cost_b_flow](https://judge.yosupo.jp/problem/min_cost_b_flow) | `src/verify/extra/graph/min_cost_b_flow_test.nim` | Runner present; certificate separate |
| [minimum_diameter_spanning_tree](https://judge.yosupo.jp/problem/minimum_diameter_spanning_tree) | — | Unclassified |
| [minimum_spanning_tree](https://judge.yosupo.jp/problem/minimum_spanning_tree) | — | Unclassified |
| [minimum_steiner_tree](https://judge.yosupo.jp/problem/minimum_steiner_tree) | — | Unclassified |
| [scc](https://judge.yosupo.jp/problem/scc) | `src/verify/scc_test.nim` | Runner present; certificate separate |
| [shortest_path](https://judge.yosupo.jp/problem/shortest_path) | `src/verify/shortest_path_test.nim`<br>`src/verify/extra/graph/yosupo_shortest_path_test.nim` | Runner present; certificate separate |
| [st_numbering](https://judge.yosupo.jp/problem/st_numbering) | — | Unclassified |
| [three_edge_connected_components](https://judge.yosupo.jp/problem/three_edge_connected_components) | — | Unclassified |
| [tree_decomposition_width_2](https://judge.yosupo.jp/problem/tree_decomposition_width_2) | — | Unclassified |
| [two_edge_connected_components](https://judge.yosupo.jp/problem/two_edge_connected_components) | — | Unclassified |
| [adjugate_matrix](https://judge.yosupo.jp/problem/adjugate_matrix) | — | Unclassified |
| [characteristic_polynomial](https://judge.yosupo.jp/problem/characteristic_polynomial) | `src/verify/extra/math/yosupo_characteristic_polynomial_test.nim` | Runner present; certificate separate |
| [hafnian_of_matrix](https://judge.yosupo.jp/problem/hafnian_of_matrix) | — | Unclassified |
| [intersection_of_f2_vector_spaces](https://judge.yosupo.jp/problem/intersection_of_f2_vector_spaces) | — | Unclassified |
| [inverse_matrix](https://judge.yosupo.jp/problem/inverse_matrix) | — | Unclassified |
| [inverse_matrix_mod_2](https://judge.yosupo.jp/problem/inverse_matrix_mod_2) | — | Unclassified |
| [matrix_det](https://judge.yosupo.jp/problem/matrix_det) | `src/verify/extra/math/yosupo_determinant_test.nim` | Runner present; certificate separate |
| [matrix_det_arbitrary_mod](https://judge.yosupo.jp/problem/matrix_det_arbitrary_mod) | — | Unclassified |
| [matrix_det_mod_2](https://judge.yosupo.jp/problem/matrix_det_mod_2) | — | Unclassified |
| [matrix_product](https://judge.yosupo.jp/problem/matrix_product) | — | Unclassified |
| [matrix_product_mod_2](https://judge.yosupo.jp/problem/matrix_product_mod_2) | — | Unclassified |
| [matrix_rank](https://judge.yosupo.jp/problem/matrix_rank) | — | Unclassified |
| [matrix_rank_mod_2](https://judge.yosupo.jp/problem/matrix_rank_mod_2) | — | Unclassified |
| [pfaffian_of_matrix](https://judge.yosupo.jp/problem/pfaffian_of_matrix) | — | Unclassified |
| [pow_of_matrix](https://judge.yosupo.jp/problem/pow_of_matrix) | — | Unclassified |
| [sparse_matrix_det](https://judge.yosupo.jp/problem/sparse_matrix_det) | — | Unclassified |
| [system_of_linear_equations](https://judge.yosupo.jp/problem/system_of_linear_equations) | `src/verify/extra/math/yosupo_system_of_linear_equations_test.nim` | Runner present; certificate separate |
| [system_of_linear_equations_mod_2](https://judge.yosupo.jp/problem/system_of_linear_equations_mod_2) | — | Unclassified |
| [bernoulli_number](https://judge.yosupo.jp/problem/bernoulli_number) | — | Unclassified |
| [counting_primes](https://judge.yosupo.jp/problem/counting_primes) | — | Unclassified |
| [counting_squarefrees](https://judge.yosupo.jp/problem/counting_squarefrees) | — | Unclassified |
| [dirichlet_convolution_and_prefix_sums](https://judge.yosupo.jp/problem/dirichlet_convolution_and_prefix_sums) | — | Unclassified |
| [dirichlet_inverse_and_prefix_sums](https://judge.yosupo.jp/problem/dirichlet_inverse_and_prefix_sums) | — | Unclassified |
| [discrete_logarithm_fixed_mod](https://judge.yosupo.jp/problem/discrete_logarithm_fixed_mod) | — | Unclassified |
| [discrete_logarithm_mod](https://judge.yosupo.jp/problem/discrete_logarithm_mod) | — | Unclassified |
| [enumerate_primes](https://judge.yosupo.jp/problem/enumerate_primes) | — | Unclassified |
| [enumerate_quotients](https://judge.yosupo.jp/problem/enumerate_quotients) | — | Unclassified |
| [factorize](https://judge.yosupo.jp/problem/factorize) | `src/verify/extra/math/yosupo_factorization_test.nim` | Runner present; certificate separate |
| [gcd_of_gaussian_integers](https://judge.yosupo.jp/problem/gcd_of_gaussian_integers) | — | Unclassified |
| [kth_root_integer](https://judge.yosupo.jp/problem/kth_root_integer) | — | Unclassified |
| [kth_root_mod](https://judge.yosupo.jp/problem/kth_root_mod) | — | Unclassified |
| [min_of_mod_of_linear](https://judge.yosupo.jp/problem/min_of_mod_of_linear) | — | Unclassified |
| [nim_product_64](https://judge.yosupo.jp/problem/nim_product_64) | — | Unclassified |
| [primality_test](https://judge.yosupo.jp/problem/primality_test) | — | Unclassified |
| [primitive_root](https://judge.yosupo.jp/problem/primitive_root) | — | Unclassified |
| [rational_approximation](https://judge.yosupo.jp/problem/rational_approximation) | `src/verify/extra/math/yosupo_rational_approximation_test.nim` | Runner present; certificate separate |
| [sqrt_mod](https://judge.yosupo.jp/problem/sqrt_mod) | — | Unclassified |
| [stern_brocot_tree](https://judge.yosupo.jp/problem/stern_brocot_tree) | — | Unclassified |
| [sum_of_floor_of_linear](https://judge.yosupo.jp/problem/sum_of_floor_of_linear) | `src/verify/floor_sum_test.nim` | Runner present; certificate separate |
| [sum_of_multiplicative_function](https://judge.yosupo.jp/problem/sum_of_multiplicative_function) | — | Unclassified |
| [sum_of_multiplicative_function_large](https://judge.yosupo.jp/problem/sum_of_multiplicative_function_large) | — | Unclassified |
| [sum_of_totient_function](https://judge.yosupo.jp/problem/sum_of_totient_function) | — | Unclassified |
| [tetration_mod](https://judge.yosupo.jp/problem/tetration_mod) | — | Unclassified |
| [two_square_sum](https://judge.yosupo.jp/problem/two_square_sum) | — | Unclassified |
| [consecutive_terms_of_linear_recurrent_sequence](https://judge.yosupo.jp/problem/consecutive_terms_of_linear_recurrent_sequence) | — | Unclassified |
| [find_linear_recurrence](https://judge.yosupo.jp/problem/find_linear_recurrence) | — | Unclassified |
| [kth_term_of_linearly_recurrent_sequence](https://judge.yosupo.jp/problem/kth_term_of_linearly_recurrent_sequence) | `src/verify/extra/math/yosupo_kth_term_of_linearly_recurrent_sequence_test.nim` | Runner present; certificate separate |
| [longest_increasing_subsequence](https://judge.yosupo.jp/problem/longest_increasing_subsequence) | `src/verify/extra/dp/longest_increasing_subsequence_test.nim` | Runner present; certificate separate |
| [permutation_group_order](https://judge.yosupo.jp/problem/permutation_group_order) | — | Unclassified |
| [sum_of_exponential_times_polynomial](https://judge.yosupo.jp/problem/sum_of_exponential_times_polynomial) | — | Unclassified |
| [sum_of_exponential_times_polynomial_limit](https://judge.yosupo.jp/problem/sum_of_exponential_times_polynomial_limit) | — | Unclassified |
| [two_sat](https://judge.yosupo.jp/problem/two_sat) | `src/verify/twosat_test.nim` | Runner present; certificate separate |
| [composition_of_formal_power_series](https://judge.yosupo.jp/problem/composition_of_formal_power_series) | `src/verify/extra/math/yosupo_composition_of_formal_power_series_test.nim` | Runner present; certificate separate |
| [composition_of_formal_power_series_large](https://judge.yosupo.jp/problem/composition_of_formal_power_series_large) | — | Unclassified |
| [compositional_inverse_of_formal_power_series](https://judge.yosupo.jp/problem/compositional_inverse_of_formal_power_series) | — | Unclassified |
| [compositional_inverse_of_formal_power_series_large](https://judge.yosupo.jp/problem/compositional_inverse_of_formal_power_series_large) | — | Unclassified |
| [conversion_from_monomial_basis_to_newton_basis](https://judge.yosupo.jp/problem/conversion_from_monomial_basis_to_newton_basis) | — | Unclassified |
| [division_of_polynomials](https://judge.yosupo.jp/problem/division_of_polynomials) | `src/verify/extra/math/division_of_polynomials_test.nim` | Runner present; certificate separate |
| [exp_of_formal_power_series](https://judge.yosupo.jp/problem/exp_of_formal_power_series) | `src/verify/extra/math/exp_of_formal_power_series_test.nim` | Runner present; certificate separate |
| [exp_of_formal_power_series_sparse](https://judge.yosupo.jp/problem/exp_of_formal_power_series_sparse) | — | Unclassified |
| [factorization_of_polynomials](https://judge.yosupo.jp/problem/factorization_of_polynomials) | — | Unclassified |
| [inv_of_formal_power_series](https://judge.yosupo.jp/problem/inv_of_formal_power_series) | `src/verify/extra/math/inv_of_formal_power_series_test.nim` | Runner present; certificate separate |
| [inv_of_formal_power_series_2d](https://judge.yosupo.jp/problem/inv_of_formal_power_series_2d) | — | Unclassified |
| [inv_of_formal_power_series_sparse](https://judge.yosupo.jp/problem/inv_of_formal_power_series_sparse) | — | Unclassified |
| [inv_of_polynomials](https://judge.yosupo.jp/problem/inv_of_polynomials) | — | Unclassified |
| [log_of_formal_power_series](https://judge.yosupo.jp/problem/log_of_formal_power_series) | `src/verify/extra/math/log_of_formal_power_series_test.nim` | Runner present; certificate separate |
| [log_of_formal_power_series_sparse](https://judge.yosupo.jp/problem/log_of_formal_power_series_sparse) | — | Unclassified |
| [multipoint_evaluation](https://judge.yosupo.jp/problem/multipoint_evaluation) | `src/verify/extra/math/yosupo_multipoint_evaluation_test.nim` | Runner present; certificate separate |
| [multipoint_evaluation_on_geometric_sequence](https://judge.yosupo.jp/problem/multipoint_evaluation_on_geometric_sequence) | — | Unclassified |
| [polynomial_interpolation](https://judge.yosupo.jp/problem/polynomial_interpolation) | — | Unclassified |
| [polynomial_interpolation_on_geometric_sequence](https://judge.yosupo.jp/problem/polynomial_interpolation_on_geometric_sequence) | — | Unclassified |
| [polynomial_root_finding](https://judge.yosupo.jp/problem/polynomial_root_finding) | — | Unclassified |
| [polynomial_taylor_shift](https://judge.yosupo.jp/problem/polynomial_taylor_shift) | `src/verify/extra/math/polynomial_taylor_shift_test.nim` | Runner present; certificate separate |
| [pow_of_formal_power_series](https://judge.yosupo.jp/problem/pow_of_formal_power_series) | `src/verify/extra/math/pow_of_formal_power_series_test.nim` | Runner present; certificate separate |
| [pow_of_formal_power_series_sparse](https://judge.yosupo.jp/problem/pow_of_formal_power_series_sparse) | — | Unclassified |
| [prefix_sum_of_polynomial](https://judge.yosupo.jp/problem/prefix_sum_of_polynomial) | — | Unclassified |
| [product_of_polynomial_sequence](https://judge.yosupo.jp/problem/product_of_polynomial_sequence) | — | Unclassified |
| [shift_of_sampling_points_of_polynomial](https://judge.yosupo.jp/problem/shift_of_sampling_points_of_polynomial) | — | Unclassified |
| [sqrt_of_formal_power_series](https://judge.yosupo.jp/problem/sqrt_of_formal_power_series) | `src/verify/extra/math/sqrt_of_formal_power_series_test.nim` | Runner present; certificate separate |
| [sqrt_of_formal_power_series_sparse](https://judge.yosupo.jp/problem/sqrt_of_formal_power_series_sparse) | — | Unclassified |
| [aplusb](https://judge.yosupo.jp/problem/aplusb) | — | Unclassified |
| [many_aplusb](https://judge.yosupo.jp/problem/many_aplusb) | — | Unclassified |
| [many_aplusb_128bit](https://judge.yosupo.jp/problem/many_aplusb_128bit) | — | Unclassified |
| [exp_of_set_power_series](https://judge.yosupo.jp/problem/exp_of_set_power_series) | — | Unclassified |
| [log_of_set_power_series](https://judge.yosupo.jp/problem/log_of_set_power_series) | — | Unclassified |
| [polynomial_composite_set_power_series](https://judge.yosupo.jp/problem/polynomial_composite_set_power_series) | — | Unclassified |
| [power_projection_of_set_power_series](https://judge.yosupo.jp/problem/power_projection_of_set_power_series) | — | Unclassified |
| [subset_convolution](https://judge.yosupo.jp/problem/subset_convolution) | — | Unclassified |
| [aho_corasick](https://judge.yosupo.jp/problem/aho_corasick) | — | Unclassified |
| [eertree](https://judge.yosupo.jp/problem/eertree) | — | Unclassified |
| [enumerate_palindromes](https://judge.yosupo.jp/problem/enumerate_palindromes) | — | Unclassified |
| [longest_common_substring](https://judge.yosupo.jp/problem/longest_common_substring) | — | Unclassified |
| [lyndon_factorization](https://judge.yosupo.jp/problem/lyndon_factorization) | — | Unclassified |
| [number_of_substrings](https://judge.yosupo.jp/problem/number_of_substrings) | `src/verify/lcp_array_test.nim`<br>`src/verify/extra/string/yosupo_number_of_substrings_test.nim` | Runner present; certificate separate |
| [palindromes_in_deque](https://judge.yosupo.jp/problem/palindromes_in_deque) | — | Unclassified |
| [prefix_substring_lcs](https://judge.yosupo.jp/problem/prefix_substring_lcs) | — | Unclassified |
| [runenumerate](https://judge.yosupo.jp/problem/runenumerate) | `src/verify/extra/string/yosupo_run_enumerate_test.nim` | Runner present; certificate separate |
| [suffixarray](https://judge.yosupo.jp/problem/suffixarray) | `src/verify/suffix_array_test.nim` | Runner present; certificate separate |
| [wildcard_pattern_matching](https://judge.yosupo.jp/problem/wildcard_pattern_matching) | — | Unclassified |
| [zalgorithm](https://judge.yosupo.jp/problem/zalgorithm) | `src/verify/z_algorithm_test.nim` | Runner present; certificate separate |
| [allow_re](https://judge.yosupo.jp/problem/allow_re) | — | Unclassified |
| [allow_tle](https://judge.yosupo.jp/problem/allow_tle) | — | Unclassified |
| [differ_id](https://judge.yosupo.jp/problem/differ_id) | — | Unclassified |
| [failed_verify](https://judge.yosupo.jp/problem/failed_verify) | — | Unclassified |
| [no_title](https://judge.yosupo.jp/problem/no_title) | — | Unclassified |
| [other_checker_place](https://judge.yosupo.jp/problem/other_checker_place) | — | Unclassified |
| [other_verifier_place](https://judge.yosupo.jp/problem/other_verifier_place) | — | Unclassified |
| [simple_aplusb](https://judge.yosupo.jp/problem/simple_aplusb) | — | Unclassified |
| [unused_gen](https://judge.yosupo.jp/problem/unused_gen) | — | Unclassified |
| [cartesian_tree](https://judge.yosupo.jp/problem/cartesian_tree) | — | Unclassified |
| [common_interval_decomposition_tree](https://judge.yosupo.jp/problem/common_interval_decomposition_tree) | — | Unclassified |
| [dynamic_tree_subtree_add_subtree_sum](https://judge.yosupo.jp/problem/dynamic_tree_subtree_add_subtree_sum) | — | Unclassified |
| [dynamic_tree_vertex_add_path_sum](https://judge.yosupo.jp/problem/dynamic_tree_vertex_add_path_sum) | `src/verify/extra/structure/yosupo_dynamic_tree_vertex_add_path_sum_link_cut_tree_test.nim` | Runner present; certificate separate |
| [dynamic_tree_vertex_add_subtree_sum](https://judge.yosupo.jp/problem/dynamic_tree_vertex_add_subtree_sum) | — | Unclassified |
| [dynamic_tree_vertex_set_path_composite](https://judge.yosupo.jp/problem/dynamic_tree_vertex_set_path_composite) | `src/verify/extra/structure/yosupo_dynamic_tree_vertex_set_path_composite_link_cut_tree_test.nim` | Runner present; certificate separate |
| [frequency_table_of_tree_distance](https://judge.yosupo.jp/problem/frequency_table_of_tree_distance) | `src/verify/extra/graph/centroid_decomposition_test.nim`<br>`src/verify/extra/graph/centroid_decomposition_test.nim` | Runner present; certificate separate |
| [jump_on_tree](https://judge.yosupo.jp/problem/jump_on_tree) | — | Unclassified |
| [lca](https://judge.yosupo.jp/problem/lca) | `src/verify/extra/tree/yosupo_lowest_common_ancestor_test.nim` | Runner present; certificate separate |
| [point_set_tree_path_composite_sum](https://judge.yosupo.jp/problem/point_set_tree_path_composite_sum) | — | Unclassified |
| [point_set_tree_path_composite_sum_fixed_root](https://judge.yosupo.jp/problem/point_set_tree_path_composite_sum_fixed_root) | — | Unclassified |
| [rooted_tree_isomorphism_classification](https://judge.yosupo.jp/problem/rooted_tree_isomorphism_classification) | — | Unclassified |
| [rooted_tree_topological_order_with_minimum_inversions](https://judge.yosupo.jp/problem/rooted_tree_topological_order_with_minimum_inversions) | — | Unclassified |
| [tree_diameter](https://judge.yosupo.jp/problem/tree_diameter) | `src/verify/extra/tree/yosupo_tree_diameter_test.nim` | Runner present; certificate separate |
| [tree_path_composite_sum](https://judge.yosupo.jp/problem/tree_path_composite_sum) | — | Unclassified |
| [vertex_add_path_sum](https://judge.yosupo.jp/problem/vertex_add_path_sum) | — | Unclassified |
| [vertex_add_range_contour_sum_on_tree](https://judge.yosupo.jp/problem/vertex_add_range_contour_sum_on_tree) | — | Unclassified |
| [vertex_add_subtree_sum](https://judge.yosupo.jp/problem/vertex_add_subtree_sum) | — | Unclassified |
| [vertex_get_range_contour_add_on_tree](https://judge.yosupo.jp/problem/vertex_get_range_contour_add_on_tree) | — | Unclassified |
| [vertex_set_path_composite](https://judge.yosupo.jp/problem/vertex_set_path_composite) | — | Unclassified |
