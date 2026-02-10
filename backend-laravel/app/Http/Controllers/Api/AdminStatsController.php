<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Category;
use App\Models\Expense;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminStatsController extends Controller
{
    public function systemStats()
    {
        $totalUsers = User::where('role', 'user')->count();
        $totalExpenses = Expense::count();
        $totalAmount = Expense::sum('amount');
        $avgPerUser = $totalUsers > 0 ? $totalAmount / $totalUsers : 0;

        return response()->json([
            'success' => true,
            'stats' => [
                'total_users' => $totalUsers,
                'total_expenses' => $totalExpenses,
                'total_amount' => $totalAmount,
                'avg_per_user' => $avgPerUser,
            ],
        ]);
    }

    public function topCategories()
    {
        $categories = Category::withCount('expenses')
            ->orderBy('expenses_count', 'desc')
            ->take(5)
            ->get();

        return response()->json([
            'success' => true,
            'categories' => $categories,
        ]);
    }

    public function topSpenders()
    {
        $users = User::where('role', 'user')
            ->withSum('expenses', 'amount')
            ->orderBy('expenses_sum_amount', 'desc')
            ->take(5)
            ->get();

        return response()->json([
            'success' => true,
            'users' => $users,
        ]);
    }

    public function expenseTrend(Request $request)
    {
        $months = $request->input('months', 6);

        $trend = Expense::select(
                DB::raw('YEAR(date) as year'),
                DB::raw('MONTH(date) as month'),
                DB::raw('SUM(amount) as total')
            )
            ->where('date', '>=', now()->subMonths($months))
            ->groupBy('year', 'month')
            ->orderBy('year')
            ->orderBy('month')
            ->get();

        return response()->json([
            'success' => true,
            'trend' => $trend,
        ]);
    }

    public function categoryDistribution()
    {
        $distribution = Expense::select('category_id', DB::raw('SUM(amount) as total'))
            ->groupBy('category_id')
            ->with('category:id,name,icon,color')
            ->get();

        return response()->json([
            'success' => true,
            'distribution' => $distribution,
        ]);
    }
}
