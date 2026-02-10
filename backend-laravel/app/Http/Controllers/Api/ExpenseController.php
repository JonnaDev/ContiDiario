<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Expense;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ExpenseController extends Controller
{
    public function index(Request $request)
    {
        $userId = $request->user()->id;

        $expenses = Expense::where('user_id', $userId)
            ->with(['category:id,name,icon,color', 'user:id,username'])
            ->orderBy('date', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'expenses' => $expenses,
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'amount' => 'required|numeric|min:0',
            'category_id' => 'required|exists:categories,id',
            'date' => 'required|date',
            'description' => 'nullable|string',
        ]);

        $expense = Expense::create([
            'amount' => $request->amount,
            'category_id' => $request->category_id,
            'user_id' => $request->user()->id,
            'date' => $request->date,
            'description' => $request->description,
        ]);

        $expense->load('category:id,name,icon,color');

        return response()->json([
            'success' => true,
            'expense' => $expense,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $expense = Expense::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->firstOrFail();

        $request->validate([
            'amount' => 'sometimes|numeric|min:0',
            'category_id' => 'sometimes|exists:categories,id',
            'date' => 'sometimes|date',
            'description' => 'nullable|string',
        ]);

        $expense->update($request->only(['amount', 'category_id', 'date', 'description']));
        $expense->load('category:id,name,icon,color');

        return response()->json([
            'success' => true,
            'expense' => $expense,
        ]);
    }

    public function destroy(Request $request, $id)
    {
        $expense = Expense::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->firstOrFail();

        $expense->delete();

        return response()->json([
            'success' => true,
            'message' => 'Gasto eliminado exitosamente',
        ]);
    }

    public function stats(Request $request)
    {
        $userId = $request->user()->id;
        $now = now();

        // Monthly total
        $monthTotal = Expense::where('user_id', $userId)
            ->whereYear('date', $now->year)
            ->whereMonth('date', $now->month)
            ->sum('amount');

        // Today total
        $todayTotal = Expense::where('user_id', $userId)
            ->whereDate('date', $now->toDateString())
            ->sum('amount');

        // By category
        $byCategory = Expense::where('user_id', $userId)
            ->whereYear('date', $now->year)
            ->whereMonth('date', $now->month)
            ->select('category_id', DB::raw('SUM(amount) as total'), DB::raw('COUNT(*) as count'))
            ->groupBy('category_id')
            ->with('category:id,name,icon,color')
            ->get();

        return response()->json([
            'success' => true,
            'stats' => [
                'month_total' => $monthTotal,
                'today_total' => $todayTotal,
                'by_category' => $byCategory,
            ],
        ]);
    }
}
