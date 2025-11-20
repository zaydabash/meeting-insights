import { useEffect, useState } from 'react';
import { useParams, Link, useNavigate } from 'react-router-dom';
import { format } from 'date-fns';
import { apiClient } from '../services/api';
import type { Meeting, ActionItemUpdate } from '../types/api';

export function MeetingDetailPage() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [meeting, setMeeting] = useState<Meeting | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [updatingItemId, setUpdatingItemId] = useState<number | null>(null);

  useEffect(() => {
    if (id) {
      loadMeeting(parseInt(id));
    }
  }, [id]);

  const loadMeeting = async (meetingId: number) => {
    try {
      setLoading(true);
      const meetingData = await apiClient.getMeeting(meetingId);
      setMeeting(meetingData);
    } catch (err: any) {
      setError(err.response?.data?.detail || 'Failed to load meeting');
    } finally {
      setLoading(false);
    }
  };

  const handleUpdateActionItem = async (
    itemId: number,
    update: ActionItemUpdate
  ) => {
    if (!meeting) return;

    try {
      setUpdatingItemId(itemId);
      await apiClient.updateActionItem(meeting.id, itemId, update);
      await loadMeeting(meeting.id); // Reload to get updated data
    } catch (err: any) {
      setError(err.response?.data?.detail || 'Failed to update action item');
    } finally {
      setUpdatingItemId(null);
    }
  };

  const getSentimentColor = (label: string | null) => {
    switch (label?.toLowerCase()) {
      case 'positive':
        return 'text-green-600 bg-green-50';
      case 'negative':
        return 'text-red-600 bg-red-50';
      default:
        return 'text-gray-600 bg-gray-50';
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-gray-600">Loading meeting...</div>
      </div>
    );
  }

  if (!meeting) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-red-600">Meeting not found</div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <nav className="bg-white shadow">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between h-16">
            <div className="flex items-center">
              <Link
                to="/meetings"
                className="text-indigo-600 hover:text-indigo-900 mr-4"
              >
                ← Back to Meetings
              </Link>
              <h1 className="text-xl font-semibold text-gray-900">
                {meeting.title || 'Meeting Details'}
              </h1>
            </div>
          </div>
        </div>
      </nav>

      <main className="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
        <div className="px-4 py-6 sm:px-0">
          {error && (
            <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-4">
              {error}
            </div>
          )}

          <div className="bg-white shadow rounded-lg overflow-hidden">
            <div className="px-6 py-4 border-b border-gray-200">
              <div className="flex items-center justify-between">
                <div>
                  <h2 className="text-2xl font-bold text-gray-900">
                    {meeting.title || 'Untitled Meeting'}
                  </h2>
                  <p className="mt-1 text-sm text-gray-500">
                    {format(new Date(meeting.created_at), 'MMMM d, yyyy h:mm a')}
                  </p>
                </div>
                <div className="flex gap-2">
                  {meeting.sentiment_label && (
                    <span
                      className={`inline-flex items-center px-3 py-1 rounded-full text-sm font-medium ${getSentimentColor(
                        meeting.sentiment_label
                      )}`}
                    >
                      {meeting.sentiment_label}
                      {meeting.sentiment_score !== null &&
                        ` (${meeting.sentiment_score.toFixed(2)})`}
                    </span>
                  )}
                  <span
                    className={`inline-flex items-center px-3 py-1 rounded-full text-sm font-medium ${
                      meeting.status === 'completed'
                        ? 'text-green-600 bg-green-50'
                        : meeting.status === 'processing'
                        ? 'text-blue-600 bg-blue-50'
                        : 'text-yellow-600 bg-yellow-50'
                    }`}
                  >
                    {meeting.status}
                  </span>
                </div>
              </div>
            </div>

            <div className="px-6 py-4">
              {meeting.summary && (
                <div className="mb-6">
                  <h3 className="text-lg font-medium text-gray-900 mb-2">Summary</h3>
                  <p className="text-gray-700">{meeting.summary}</p>
                </div>
              )}

              <div className="mb-6">
                <h3 className="text-lg font-medium text-gray-900 mb-3">
                  Action Items ({meeting.action_items.length})
                </h3>
                {meeting.action_items.length === 0 ? (
                  <p className="text-gray-500 text-sm">No action items found.</p>
                ) : (
                  <ul className="space-y-3">
                    {meeting.action_items.map((item) => (
                      <li
                        key={item.id}
                        className="border border-gray-200 rounded-lg p-4 bg-gray-50"
                      >
                        <div className="flex items-start justify-between">
                          <div className="flex-1">
                            <textarea
                              defaultValue={item.description}
                              onBlur={(e) => {
                                if (e.target.value !== item.description) {
                                  handleUpdateActionItem(item.id, {
                                    description: e.target.value,
                                  });
                                }
                              }}
                              className="w-full p-2 border border-gray-300 rounded-md text-sm"
                              rows={2}
                            />
                            <div className="mt-2 flex items-center gap-4 text-xs text-gray-500">
                              <select
                                value={item.status}
                                onChange={(e) =>
                                  handleUpdateActionItem(item.id, {
                                    status: e.target.value,
                                  })
                                }
                                disabled={updatingItemId === item.id}
                                className="border border-gray-300 rounded px-2 py-1"
                              >
                                <option value="open">Open</option>
                                <option value="in_progress">In Progress</option>
                                <option value="completed">Completed</option>
                                <option value="cancelled">Cancelled</option>
                              </select>
                              {item.priority && (
                                <span className="px-2 py-1 bg-gray-200 rounded">
                                  {item.priority}
                                </span>
                              )}
                              {item.due_date && (
                                <span>Due: {format(new Date(item.due_date), 'MMM d, yyyy')}</span>
                              )}
                            </div>
                          </div>
                        </div>
                      </li>
                    ))}
                  </ul>
                )}
              </div>

              <div>
                <h3 className="text-lg font-medium text-gray-900 mb-3">
                  Decisions ({meeting.decisions.length})
                </h3>
                {meeting.decisions.length === 0 ? (
                  <p className="text-gray-500 text-sm">No decisions recorded.</p>
                ) : (
                  <ul className="space-y-2">
                    {meeting.decisions.map((decision) => (
                      <li
                        key={decision.id}
                        className="border-l-4 border-indigo-500 pl-4 py-2 bg-indigo-50 rounded"
                      >
                        <p className="text-gray-700">{decision.description}</p>
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>
  );
}

